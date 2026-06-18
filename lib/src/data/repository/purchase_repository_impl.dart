import '../../../store_purchase_kit.dart';
import '../../domain/repository/purchase_repository.dart';
import '../../core/transaction/purchase_mutex.dart';
import '../../core/transaction/transaction_state_machine.dart';
import '../datasource/native/store_native_bridge.dart';
import '../../core/hardening/idempotency_manager.dart';

class PurchaseRepositoryImpl implements PurchaseRepository {
  final StoreNativeBridge bridge;
  final IdempotencyManager _idempotency = IdempotencyManager();

  final PurchaseMutex mutex = PurchaseMutex.instance;

  final TransactionStateMachine stateMachine = TransactionStateMachine();

  PurchaseRepositoryImpl({required this.bridge});

  @override
  Future<void> initialize() async {
    await bridge.initialize();
  }

  @override
  Future<void> purchase({
    required String productId,
    required String orderId,
    required String userId,
    Map<String, dynamic>? extra,
  }) async {
    if (_idempotency.isProcessed(orderId)) {
      throw Exception("Duplicate order blocked");
    }

    stateMachine.move(PurchaseStatus.loading);
    stateMachine.move(PurchaseStatus.pending);
    stateMachine.move(PurchaseStatus.purchasing);

    await bridge.purchase({
      "productId": productId,
      "orderId": orderId,
      "userId": userId,
      "extra": extra,
    });

    _idempotency.markProcessed(orderId);
  }

  @override
  Future<List<PurchaseResult>> getPurchases() async {
    final raw =
        await bridge.getPurchases() as List<Map<String, dynamic>>? ?? [];

    return raw.map((e) => PurchaseResult.fromMap(e)).toList();
  }

  @override
  Future<List<PurchaseResult>> restorePurchases() async {
    await bridge.restore();

    final raw =
        await bridge.getPurchases() as List<Map<String, dynamic>>? ?? [];

    return raw.map((e) => PurchaseResult.fromMap(e)).toList();
  }

  @override
  Future<void> acknowledge({required String purchaseToken}) async {
    await bridge.acknowledge(purchaseToken);
  }

  @override
  Future<void> consume({required String purchaseToken}) async {
    await bridge.consume(purchaseToken);
  }

  @override
  Future<void> finishPurchase({required String transactionId}) async {
    await bridge.finishPurchase(transactionId);
  }

  @override
  Future<List<PurchaseItem>> getProducts() async {
    return [];
  }
}
