package com.it36vn.store_purchase_kit.channel

import com.it36vn.store_purchase_kit.billing.BillingManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.BinaryMessenger

class PurchaseMethodChannel(
    messenger: BinaryMessenger,
    private val billingManager: BillingManager
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(
        messenger,
        "store_purchase_kit/method"
    )

    fun register() {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result
    ) {
        when (call.method) {

            "initialize" -> {
                billingManager.initialize()
                result.success(true)
            }

            "purchase" -> {
                val productId = call.argument<String>("productId") ?: ""
                val orderId = call.argument<String>("orderId") ?: ""
                val userId = call.argument<String>("userId") ?: ""
                val extra = call.argument<Map<String, Any>>("extra")

                billingManager.purchase(productId, orderId, userId, extra)
                result.success(true)
            }

            "restore" -> {
                billingManager.restore()
                result.success(true)
            }

            "getPurchases" -> {
                result.success(billingManager.getPurchases())
            }

            "acknowledge" -> {
                val token = call.argument<String>("token") ?: ""
                billingManager.acknowledge(token)
                result.success(true)
            }

            "consume" -> {
                val token = call.argument<String>("token") ?: ""
                billingManager.consume(token)
                result.success(true)
            }

            "finishPurchase" -> {
                val transactionId = call.argument<String>("transactionId") ?: ""
                billingManager.finishPurchase(transactionId)
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }
}
