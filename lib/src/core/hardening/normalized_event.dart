class NormalizedEvent {
  final String status;
  final String? transactionId;
  final String? productId;
  final String? orderId;
  final String? purchaseToken;
  final String? message;
  final Map<String, dynamic>? raw;

  const NormalizedEvent({
    required this.status,
    this.transactionId,
    this.productId,
    this.orderId,
    this.purchaseToken,
    this.message,
    this.raw,
  });

  factory NormalizedEvent.fromMap(Map map) {
    return NormalizedEvent(
      status: map["status"] as String? ?? "unknown",
      transactionId: map["transactionId"] as String?,
      productId: map["productId"] as String?,
      orderId: map["orderId"] as String?,
      purchaseToken: map["purchaseToken"] as String?,
      message: map["message"] as String?,
      raw: Map<String, dynamic>.from(map),
    );
  }
}
