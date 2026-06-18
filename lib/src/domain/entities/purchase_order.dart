class PurchaseOrder {
  final String orderId;
  final String userId;
  final String productId;
  final Map<String, dynamic>? extra;

  const PurchaseOrder({
    required this.orderId,
    required this.userId,
    required this.productId,
    this.extra,
  });
}
