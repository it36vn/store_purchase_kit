import '../repository/purchase_repository.dart';

class PurchaseUseCase {
  final PurchaseRepository repository;

  const PurchaseUseCase(this.repository);

  Future<void> call({
    required String productId,
    required String orderId,
    required String userId,
    Map<String, dynamic>? extra,
  }) {
    return repository.purchase(
      productId: productId,
      orderId: orderId,
      userId: userId,
      extra: extra,
    );
  }
}
