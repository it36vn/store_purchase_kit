package com.it36vn.store_purchase_kit.billing

import android.app.Activity
import com.android.billingclient.api.AcknowledgePurchaseParams
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.ConsumeParams
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import io.flutter.plugin.common.EventChannel
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

class BillingManager {

    private data class PurchaseRequest(
        val orderId: String,
        val userId: String,
        val extra: Map<String, Any>?
    )

    private var activity: Activity? = null
    private var eventSink: EventChannel.EventSink? = null
    private var billingClient: BillingClient? = null

    private val requestsByProduct = mutableMapOf<String, PurchaseRequest>()
    private val tokensByTransaction = mutableMapOf<String, String>()

    fun attachActivity(activity: Activity) {
        this.activity = activity
    }

    fun detachActivity() {
        this.activity = null
    }

    fun initialize() {
        val currentActivity = activity ?: run {
            sendEvent(
                mapOf(
                    "status" to "failed",
                    "message" to "Activity is not attached"
                )
            )
            return
        }

        billingClient = BillingClient.newBuilder(currentActivity)
            .setListener(purchaseListener)
            .enablePendingPurchases(
                PendingPurchasesParams.newBuilder()
                    .enableOneTimeProducts()
                    .build()
            )
            .build()

        billingClient?.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(billingResult: BillingResult) {
                if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                    sendEvent(mapOf("status" to "ready"))
                } else {
                    sendEvent(
                        mapOf(
                            "status" to "failed",
                            "message" to billingResult.debugMessage
                        )
                    )
                }
            }

            override fun onBillingServiceDisconnected() {
                sendEvent(mapOf("status" to "disconnected"))
            }
        })
    }

    fun purchase(
        productId: String,
        orderId: String,
        userId: String,
        extra: Map<String, Any>?
    ) {
        val currentActivity = activity ?: run {
            sendEvent(
                mapOf(
                    "status" to "failed",
                    "message" to "Activity is not attached"
                )
            )
            return
        }

        val client = billingClient ?: run {
            sendEvent(
                mapOf(
                    "status" to "failed",
                    "message" to "Billing client is not initialized"
                )
            )
            return
        }

        requestsByProduct[productId] = PurchaseRequest(orderId, userId, extra)

        val productType = if (extra?.get("productType") == "subs") {
            BillingClient.ProductType.SUBS
        } else {
            BillingClient.ProductType.INAPP
        }

        val queryParams = QueryProductDetailsParams.newBuilder()
            .setProductList(
                listOf(
                    QueryProductDetailsParams.Product.newBuilder()
                        .setProductId(productId)
                        .setProductType(productType)
                        .build()
                )
            )
            .build()

        client.queryProductDetailsAsync(queryParams) { result, productDetailsList ->
            if (result.responseCode != BillingClient.BillingResponseCode.OK) {
                sendEvent(
                    mapOf(
                        "status" to "failed",
                        "message" to result.debugMessage
                    )
                )
                return@queryProductDetailsAsync
            }

            val productDetails = productDetailsList.firstOrNull()
            if (productDetails == null) {
                sendEvent(
                    mapOf(
                        "status" to "failed",
                        "message" to "Product not found"
                    )
                )
                return@queryProductDetailsAsync
            }

            val params = BillingFlowParams.newBuilder()
                .setProductDetailsParamsList(
                    listOf(buildProductDetailsParams(productDetails, productType))
                )
                .build()

            client.launchBillingFlow(currentActivity, params)
        }
    }

    fun queryProducts(productIds: List<String>) {
        val params = QueryProductDetailsParams.newBuilder()
            .setProductList(
                productIds.map {
                    QueryProductDetailsParams.Product.newBuilder()
                        .setProductId(it)
                        .setProductType(BillingClient.ProductType.INAPP)
                        .build()
                }
            ).build()

        billingClient?.queryProductDetailsAsync(params) { _, productDetailsList ->
            val products = productDetailsList.map {
                mapOf(
                    "productId" to it.productId,
                    "title" to it.title,
                    "description" to it.description,
                    "price" to it.oneTimePurchaseOfferDetails?.formattedPrice
                )
            }

            sendEvent(
                mapOf(
                    "status" to "products",
                    "data" to products
                )
            )
        }
    }

    fun restore() {
        billingClient?.queryPurchasesAsync(
            QueryPurchasesParams.newBuilder()
                .setProductType(BillingClient.ProductType.INAPP)
                .build()
        ) { _, purchases ->
            sendEvent(
                mapOf(
                    "status" to "restored",
                    "data" to purchases.map {
                        purchaseToMap(it).toMutableMap().apply {
                            put("status", "restored")
                        }
                    }
                )
            )
        }
    }

    fun getPurchases(): List<Map<String, Any>> {
        return emptyList()
    }

    fun acknowledge(token: String) {
        val params = AcknowledgePurchaseParams.newBuilder()
            .setPurchaseToken(token)
            .build()

        billingClient?.acknowledgePurchase(params) { }
    }

    fun consume(token: String) {
        val params = ConsumeParams.newBuilder()
            .setPurchaseToken(token)
            .build()

        billingClient?.consumeAsync(params) { _, _ -> }
    }

    fun finishPurchase(transactionId: String) {
        val token = tokensByTransaction[transactionId] ?: transactionId
        acknowledge(token)
    }

    private fun buildProductDetailsParams(
        productDetails: ProductDetails,
        productType: String
    ): BillingFlowParams.ProductDetailsParams {
        val builder = BillingFlowParams.ProductDetailsParams.newBuilder()
            .setProductDetails(productDetails)

        if (productType == BillingClient.ProductType.SUBS) {
            val offerToken = productDetails.subscriptionOfferDetails
                ?.firstOrNull()
                ?.offerToken

            if (offerToken != null) {
                builder.setOfferToken(offerToken)
            }
        }

        return builder.build()
    }

    private val purchaseListener = PurchasesUpdatedListener { result, purchases ->
        when (result.responseCode) {
            BillingClient.BillingResponseCode.OK -> {
                purchases?.forEach { purchase ->
                    val event = purchaseToMap(purchase).toMutableMap()
                    event["status"] = if (
                        purchase.purchaseState == Purchase.PurchaseState.PENDING
                    ) {
                        "pending"
                    } else {
                        "purchased"
                    }
                    sendEvent(event)
                }
            }

            BillingClient.BillingResponseCode.USER_CANCELED -> {
                sendEvent(mapOf("status" to "cancelled"))
            }

            else -> {
                sendEvent(
                    mapOf(
                        "status" to "failed",
                        "message" to result.debugMessage
                    )
                )
            }
        }
    }

    private fun purchaseToMap(purchase: Purchase): Map<String, Any> {
        val productId = purchase.products.firstOrNull() ?: ""
        val request = requestsByProduct[productId]
        val transactionId = purchase.orderId ?: purchase.purchaseToken

        tokensByTransaction[transactionId] = purchase.purchaseToken

        return mapOf(
            "transactionId" to transactionId,
            "originalTransactionId" to transactionId,
            "orderId" to (request?.orderId ?: purchase.orderId ?: ""),
            "userId" to (request?.userId ?: ""),
            "productId" to productId,
            "purchaseToken" to purchase.purchaseToken,
            "receipt" to purchase.originalJson,
            "signature" to purchase.signature,
            "platform" to "android",
            "environment" to "production",
            "purchaseTime" to isoTime(purchase.purchaseTime),
            "raw" to mapOf(
                "orderId" to (purchase.orderId ?: ""),
                "products" to purchase.products,
                "purchaseState" to purchase.purchaseState,
                "isAcknowledged" to purchase.isAcknowledged,
                "isAutoRenewing" to purchase.isAutoRenewing,
                "extra" to (request?.extra ?: emptyMap<String, Any>())
            )
        )
    }

    private fun isoTime(timeMillis: Long): String {
        val formatter = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US)
        formatter.timeZone = TimeZone.getTimeZone("UTC")
        return formatter.format(Date(timeMillis))
    }

    fun setEventSink(sink: EventChannel.EventSink?) {
        this.eventSink = sink
    }

    private fun sendEvent(data: Map<String, Any>) {
        activity?.runOnUiThread {
            eventSink?.success(data)
        }
    }

    fun destroy() {
        billingClient?.endConnection()
        billingClient = null
    }
}
