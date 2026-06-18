import '../../model/purchase_result.dart';
import '../repository/purchase_repository.dart';

class GetPurchasesUseCase {
  final PurchaseRepository repository;

  const GetPurchasesUseCase(this.repository);

  Future<List<PurchaseResult>> call() {
    return repository.getPurchases();
  }
}
