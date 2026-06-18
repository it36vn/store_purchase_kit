import '../../model/purchase_result.dart';
import '../repository/purchase_repository.dart';

class RestoreUseCase {
  final PurchaseRepository repository;

  const RestoreUseCase(this.repository);

  Future<List<PurchaseResult>> call() {
    return repository.restorePurchases();
  }
}
