import '../repository/purchase_repository.dart';

class AcknowledgeUseCase {
  final PurchaseRepository repository;

  const AcknowledgeUseCase(this.repository);

  Future<void> call({required String purchaseToken}) {
    return repository.acknowledge(purchaseToken: purchaseToken);
  }
}
