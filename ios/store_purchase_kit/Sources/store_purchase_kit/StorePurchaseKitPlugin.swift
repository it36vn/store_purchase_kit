import Flutter
import UIKit
import StoreKit

@available(iOS 15.0, *)
public class StorePurchaseKitPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?
    private var storeManager: StoreKitManager!

    public static func register(with registrar: FlutterPluginRegistrar) {
        let methodChannel = FlutterMethodChannel(
            name: "store_purchase_kit/method",
            binaryMessenger: registrar.messenger()
        )

        let eventChannel = FlutterEventChannel(
            name: "store_purchase_kit/event",
            binaryMessenger: registrar.messenger()
        )

        let instance = StorePurchaseKitPlugin()

        instance.storeManager = StoreKitManager(eventSink: nil)

        registrar.addMethodCallDelegate(instance, channel: methodChannel)
        eventChannel.setStreamHandler(instance)
    }

    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        storeManager.setEventSink(events)
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        storeManager.setEventSink(nil)
        return nil
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {

        switch call.method {

        case "initialize":
            storeManager.initialize()
            result(true)

        case "purchase":
            if let args = call.arguments as? [String: Any],
               let productId = args["productId"] as? String,
               let orderId = args["orderId"] as? String,
               let userId = args["userId"] as? String {

                Task {
                    await storeManager.purchase(
                        productId: productId,
                        orderId: orderId,
                        userId: userId
                    )
                }

                result(true)
            } else {
                result(false)
            }

        case "restore":
            Task {
                await storeManager.restore()
            }
            result(true)

        case "getPurchases":
            result(storeManager.getPurchases())

        case "acknowledge":
            result(true)

        case "consume":
            result(true)

        case "finishPurchase":
            if let args = call.arguments as? [String: Any],
               let transactionId = args["transactionId"] as? String {

                Task {
                    await storeManager.finishPurchase(
                        transactionId: transactionId
                    )
                }

                result(true)
            } else {
                result(false)
            }

        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
