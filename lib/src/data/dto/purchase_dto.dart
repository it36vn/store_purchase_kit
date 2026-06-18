class PurchaseDto {
  final String transactionId;
  final String orderId;
  final String userId;
  final String productId;
  final String purchaseToken;
  final String receipt;
  final String signature;
  final String platform;
  final String environment;
  final String status;
  final int purchaseTime;

  const PurchaseDto({
    required this.transactionId,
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
  });

  Map<String, dynamic> toMap() {
    return {
      "transactionId": transactionId,
      "orderId": orderId,
      "userId": userId,
      "productId": productId,
      "purchaseToken": purchaseToken,
      "receipt": receipt,
      "signature": signature,
      "platform": platform,
      "environment": environment,
      "status": status,
      "purchaseTime": purchaseTime,
    };
  }

  factory PurchaseDto.fromMap(Map<String, dynamic> map) {
    return PurchaseDto(
      transactionId: map["transactionId"] as String? ?? "",
      orderId: map["orderId"] as String? ?? "",
      userId: map["userId"] as String? ?? "",
      productId: map["productId"] as String? ?? "",
      purchaseToken: map["purchaseToken"] as String? ?? "",
      receipt: map["receipt"] as String? ?? "",
      signature: map["signature"] as String? ?? "",
      platform: map["platform"] as String? ?? "",
      environment: map["environment"] as String? ?? "production",
      status: map["status"] as String? ?? "failed",
      purchaseTime: map["purchaseTime"] as int? ?? 0,
    );
  }
}
