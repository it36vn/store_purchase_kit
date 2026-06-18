package com.it36vn.store_purchase_kit

import android.app.Activity
import androidx.annotation.NonNull
import com.it36vn.store_purchase_kit.channel.PurchaseEventChannel
import com.it36vn.store_purchase_kit.channel.PurchaseMethodChannel
import com.it36vn.store_purchase_kit.billing.BillingManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BinaryMessenger

/** StorePurchaseKitPlugin */
class StorePurchaseKitPlugin : FlutterPlugin, ActivityAware {

    private lateinit var billingManager: BillingManager
    private lateinit var methodChannel: PurchaseMethodChannel
    private lateinit var eventChannel: PurchaseEventChannel

    private var activity: Activity? = null

    override fun onAttachedToEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        val messenger: BinaryMessenger = binding.binaryMessenger

        billingManager = BillingManager()

        methodChannel = PurchaseMethodChannel(messenger, billingManager)
        eventChannel = PurchaseEventChannel(messenger, billingManager)

        methodChannel.register()
        eventChannel.register()
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.dispose()
        eventChannel.dispose()
        billingManager.destroy()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        billingManager.attachActivity(binding.activity)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
        billingManager.detachActivity()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        billingManager.attachActivity(binding.activity)
    }

    override fun onDetachedFromActivity() {
        activity = null
        billingManager.detachActivity()
    }
}
