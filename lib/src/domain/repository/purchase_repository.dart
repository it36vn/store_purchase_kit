import '../../model/purchase_item.dart';
import '../../model/purchase_result.dart';

abstract class PurchaseRepository {
  Future<void> initialize();

  Future<List<PurchaseItem>> getProducts();

  Future<void> purchase({
    required String productId,
    required String orderId,
    required String userId,
    Map<String, dynamic>? extra,
  });

  Future<List<PurchaseResult>> getPurchases();

  Future<List<PurchaseResult>> restorePurchases();

  Future<void> acknowledge({required String purchaseToken});

  Future<void> consume({required String purchaseToken});

  Future<void> finishPurchase({required String transactionId});
}
