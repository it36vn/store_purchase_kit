class IdempotencyManager {
  final Set<String> _processedOrders = {};

  bool isProcessed(String orderId) {
    return _processedOrders.contains(orderId);
  }

  void markProcessed(String orderId) {
    _processedOrders.add(orderId);
  }

  void clear() {
    _processedOrders.clear();
  }
}
