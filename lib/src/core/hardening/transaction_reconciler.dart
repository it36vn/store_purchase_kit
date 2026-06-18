import '../../model/purchase_result.dart';

class TransactionReconciler {
  final Map<String, PurchaseResult> _cache = {};

  void add(PurchaseResult result) {
    _cache[result.transactionId] = result;
  }

  PurchaseResult? get(String transactionId) {
    return _cache[transactionId];
  }

  List<PurchaseResult> all() {
    return _cache.values.toList();
  }

  void clear() {
    _cache.clear();
  }
}
