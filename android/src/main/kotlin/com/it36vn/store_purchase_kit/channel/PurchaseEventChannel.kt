package com.it36vn.store_purchase_kit.channel

import com.it36vn.store_purchase_kit.billing.BillingManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel

class PurchaseEventChannel(
    messenger: BinaryMessenger,
    private val billingManager: BillingManager
) {

    private val channel = EventChannel(
        messenger,
        "store_purchase_kit/event"
    )

    private var sink: EventChannel.EventSink? = null

    fun register() {
        channel.setStreamHandler(object :
            EventChannel.StreamHandler {

            override fun onListen(
                arguments: Any?,
                events: EventChannel.EventSink?
            ) {
                sink = events
                billingManager.setEventSink(events)
            }

            override fun onCancel(arguments: Any?) {
                sink = null
                billingManager.setEventSink(null)
            }
        })
    }

    fun dispose() {
        channel.setStreamHandler(null)
        sink = null
    }
}