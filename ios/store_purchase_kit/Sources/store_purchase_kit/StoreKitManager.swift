import Foundation
import Flutter
import StoreKit

@available(iOS 15.0, *)
class StoreKitManager {

    private var products: [Product] = []
    private var eventSink: FlutterEventSink?

    private var entitlements: [String: Transaction] = [:]
    private var pendingTransactions: [String: Transaction] = [:]
    private var purchaseRequests: [String: [String: Any]] = [:]

    init(eventSink: FlutterEventSink?) {
        self.eventSink = eventSink
    }

    func setEventSink(_ sink: FlutterEventSink?) {
        self.eventSink = sink
    }

    // MARK: INIT
    func initialize() {
        Task {
            await listenForTransactions()
        }
    }


    private func cacheTransaction(_ transaction: Transaction) {
        entitlements[transaction.productID] = transaction
    }

    // MARK: PURCHASE
    func purchase(productId: String, orderId: String, userId: String) async {

        do {
            let product = try await Product.products(for: [productId]).first

            guard let product = product else {
                sendEvent([
                    "status": "failed",
                    "message": "Product not found"
                ])
                return
            }

            let result = try await product.purchase()

            switch result {

            case .success(let verification):
                switch verification {

                case .verified(let transaction):

                    cacheTransaction(transaction)
                    cachePendingTransaction(transaction)

                    purchaseRequests[productId] = [
                        "orderId": orderId,
                        "userId": userId
                    ]

                    sendEvent(transactionEvent(
                        transaction,
                        status: "purchased",
                        orderId: orderId,
                        userId: userId
                    ))

                case .unverified(_, let error):
                    sendEvent([
                        "status": "failed",
                        "message": error.localizedDescription
                    ])
                }

            case .pending:
                sendEvent([
                    "status": "pending"
                ])

            case .userCancelled:
                sendEvent([
                    "status": "cancelled"
                ])

            @unknown default:
                sendEvent([
                    "status": "failed",
                    "message": "Unknown purchase state"
                ])
            }

        } catch {
            sendEvent([
                "status": "failed",
                "message": error.localizedDescription
            ])
        }
    }

    // MARK: RESTORE
    func restore() async {
        var restored: [[String: Any]] = []

        for await result in Transaction.all {

            switch result {

            case .verified(let transaction):

                cachePendingTransaction(transaction)
                restored.append(transactionEvent(transaction, status: "restored"))

            case .unverified:
                continue
            }
        }

        sendEvent([
            "status": "restored",
            "data": restored
        ])
    }

    // MARK: GET PURCHASES
    func getPurchases() -> [[String: Any]] {
        return []
    }

    func finishPurchase(transactionId: String) async {
        guard let transaction = pendingTransactions[transactionId] else {
            return
        }

        await transaction.finish()
        pendingTransactions.removeValue(forKey: transactionId)
    }

    // MARK: LISTENER
    private func listenForTransactions() async {
        for await result in Transaction.updates {

            switch result {

            case .verified(let transaction):

                cachePendingTransaction(transaction)
                sendEvent(transactionEvent(transaction, status: "purchased"))

            case .unverified(_, let error):

                sendEvent([
                    "status": "failed",
                    "message": error.localizedDescription
                ])
            }
        }
    }

    // MARK: EVENT
    private func sendEvent(_ data: [String: Any]) {
        DispatchQueue.main.async {
            self.eventSink?(data)
        }
    }

    private func cachePendingTransaction(_ transaction: Transaction) {
        pendingTransactions[String(transaction.id)] = transaction
    }

    private func transactionEvent(
        _ transaction: Transaction,
        status: String,
        orderId: String? = nil,
        userId: String? = nil
    ) -> [String: Any] {
        let request = purchaseRequests[transaction.productID]
        let hostOrderId = orderId ?? request?["orderId"] as? String ?? ""
        let hostUserId = userId ?? request?["userId"] as? String ?? ""
        let transactionId = String(transaction.id)

        return [
            "status": status,
            "transactionId": transactionId,
            "originalTransactionId": String(transaction.originalID),
            "orderId": hostOrderId,
            "userId": hostUserId,
            "productId": transaction.productID,
            "purchaseToken": transactionId,
            "receipt": transactionId,
            "signature": "",
            "platform": "ios",
            "environment": "production",
            "purchaseTime": transaction.purchaseDate.ISO8601Format(),
            "raw": [
                "transactionId": transactionId,
                "originalTransactionId": String(transaction.originalID),
                "productId": transaction.productID,
                "ownershipType": String(describing: transaction.ownershipType),
                "source": "storekit2"
            ]
        ]
    }
}
