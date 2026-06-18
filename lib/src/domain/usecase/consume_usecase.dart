import '../repository/purchase_repository.dart';

class ConsumeUseCase {
  final PurchaseRepository repository;

  const ConsumeUseCase(this.repository);

  Future<void> call({required String purchaseToken}) {
    return repository.consume(purchaseToken: purchaseToken);
  }
}
