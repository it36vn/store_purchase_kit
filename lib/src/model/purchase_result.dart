import 'purchase_environment.dart';
import 'purchase_status.dart';

class PurchaseResult {
  final String transactionId;

  final String? originalTransactionId;

  final String orderId;

  final String userId;

  final String productId;

  final String purchaseToken;

  final String receipt;

  final String signature;

  final String platform;

  final PurchaseEnvironment environment;

  final PurchaseStatus status;

  final DateTime purchaseTime;

  final Map<String, dynamic>? raw;

  const PurchaseResult({
    required this.transactionId,
    required this.originalTransactionId,
    required this.orderId,
    required this.userId,
    required this.productId,
    required this.purchaseToken,
    required this.receipt,
    required this.signature,
    required this.platform,
    required this.environment,
    required this.status,
    required this.purchaseTime,
    this.raw,
  });

  factory PurchaseResult.fromMap(Map<String, dynamic> json) {
    return PurchaseResult(
      transactionId: json["transactionId"] as String? ?? "",
      originalTransactionId: json["originalTransactionId"] as String?,
      orderId: json["orderId"] as String? ?? "",
      userId: json["userId"] as String? ?? "",
      productId: json["productId"] as String? ?? "",
      purchaseToken: json["purchaseToken"] as String? ?? "",
      receipt: json["receipt"] as String? ?? "",
      signature: json["signature"] as String? ?? "",
      platform: json["platform"] as String? ?? "",
      environment: json["environment"] == "sandbox"
          ? PurchaseEnvironment.sandbox
          : PurchaseEnvironment.production,
      status: PurchaseStatus.values.firstWhere(
        (element) => element.name == (json["status"] as String? ?? "failed"),
        orElse: () => PurchaseStatus.failed,
      ),
      purchaseTime:
          DateTime.tryParse(json["purchaseTime"] as String? ?? "") ??
          DateTime.now(),
      raw: json,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "transactionId": transactionId,
      "originalTransactionId": originalTransactionId,
      "orderId": orderId,
      "userId": userId,
      "productId": productId,
      "purchaseToken": purchaseToken,
      "receipt": receipt,
      "signature": signature,
      "platform": platform,
      "environment": environment.name,
      "status": status.name,
      "purchaseTime": purchaseTime.toIso8601String(),
    };
  }
}
