import '../repository/purchase_repository.dart';

class InitializeUseCase {
  final PurchaseRepository repository;

  const InitializeUseCase(this.repository);

  Future<void> call() {
    return repository.initialize();
  }
}
