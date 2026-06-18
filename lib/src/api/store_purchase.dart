import 'dart:async';

import '../core/channel/store_channel.dart';
import '../core/hardening/backend_verification_client.dart';
import '../core/hardening/event_normalizer.dart';
import '../core/logger/store_logger.dart';
import '../core/transaction/purchase_mutex.dart';
import '../core/transaction/transaction_state_machine.dart';

import '../model/purchase_error.dart';
import '../model/purchase_result.dart';
import '../model/purchase_status.dart';
import '../model/error_code.dart';
import '../callback/purchase_callback.dart';
import '../config/purchase_config.dart';

import '../data/datasource/native/store_native_bridge.dart';
import '../data/repository/purchase_repository_impl.dart';

import '../domain/usecase/initialize_usecase.dart';
import '../domain/usecase/purchase_usecase.dart';
import '../domain/usecase/get_purchases_usecase.dart';
import '../domain/usecase/restore_usecase.dart';
import '../domain/usecase/acknowledge_usecase.dart';
import '../domain/usecase/consume_usecase.dart';
import '../core/error/error_mapper.dart';
import '../core/hardening/retry_queue.dart';
import '../core/hardening/transaction_reconciler.dart';
import '../core/hardening/backend_verification_hook.dart';

class StorePurchase {
  StorePurchase._();

  static final StorePurchase instance = StorePurchase._();

  late final StoreNativeBridge _bridge;
  late final PurchaseRepositoryImpl _repo;

  late final InitializeUseCase _initUC;
  late final PurchaseUseCase _purchaseUC;
  late final GetPurchasesUseCase _getUC;
  late final RestoreUseCase _restoreUC;
  late final AcknowledgeUseCase _acknowledgeUC;
  late final ConsumeUseCase _consumeUC;

  final RetryQueue _retryQueue = RetryQueue();
  final TransactionReconciler _reconciler = TransactionReconciler();

  BackendVerificationHook? _backend;
  late PurchaseConfig _config;

  final PurchaseMutex _mutex = PurchaseMutex.instance;

  final TransactionStateMachine _state = TransactionStateMachine();

  StreamSubscription? _subscription;

  PurchaseCallback? _callback;

  Future<void> initialize({
    required PurchaseConfig config,
    BackendVerificationClient? backendClient,
    PurchaseCallback? callback,
  }) async {
    _callback = callback;
    _config = config;

    final verificationClient =
        config.backendVerificationClient ?? backendClient;

    if (verificationClient != null) {
      _backend = BackendVerificationHook(client: verificationClient);
    } else {
      _backend = null;
    }

    if (config.enableLogger) {
      StoreLogger.enable();
    } else {
      StoreLogger.disable();
    }

    _bridge = StoreNativeBridge();

    _repo = PurchaseRepositoryImpl(bridge: _bridge);

    _initUC = InitializeUseCase(_repo);
    _purchaseUC = PurchaseUseCase(_repo);
    _getUC = GetPurchasesUseCase(_repo);
    _restoreUC = RestoreUseCase(_repo);
    _acknowledgeUC = AcknowledgeUseCase(_repo);
    _consumeUC = ConsumeUseCase(_repo);

    await _initUC.call();

    _listenStream();

    StoreLogger.info("StorePurchase initialized");
  }

  void _listenStream() {
    _subscription = StoreChannel.instance.purchaseStream().listen((event) {
      final safeEvent = EventNormalizer.toMap(event);
      _handleEvent(safeEvent);
    });
  }

  void _handleEvent(Map<String, dynamic> event) {
    try {
      StoreLogger.info("Event received: $event");

      final String status = event["status"] as String? ?? "unknown";

      switch (status) {
        case "purchased":
          _onPurchased(event);
          break;

        case "pending":
          _onPending();
          break;

        case "failed":
          _onFailed(event);
          break;

        case "cancelled":
          _onCancelled();
          break;

        case "restored":
          _onRestored(event);
          break;
      }
    } catch (e) {
      StoreLogger.error("Event parse error: $e");
    }
  }

  Future<void> purchase({
    required String productId,
    required String orderId,
    required String userId,
    Map<String, dynamic>? extra,
  }) async {
    if (_mutex.isLocked) {
      _callback?.onFailed(
        PurchaseError(
          code: PurchaseErrorCode.developerError,
          message: "Purchase already in progress",
        ),
      );
      return;
    }

    _mutex.lock();

    _callback?.onLoading();

    _state.move(PurchaseStatus.loading);

    try {
      await _purchaseUC.call(
        productId: productId,
        orderId: orderId,
        userId: userId,
        extra: extra,
      );
    } catch (e) {
      _mutex.unlock();

      _callback?.onFailed(
        PurchaseError(code: PurchaseErrorCode.unknown, message: e.toString()),
      );
    }
  }

  Future<void> purchaseSafe({
    required String productId,
    required String orderId,
    required String userId,
    Map<String, dynamic>? extra,
  }) async {
    try {
      await purchase(
        productId: productId,
        orderId: orderId,
        userId: userId,
        extra: extra,
      );
    } catch (e) {
      _callback?.onFailed(
        PurchaseError(
          code: PurchaseErrorCode.developerError,
          message: e.toString(),
        ),
      );
    }
  }

  Future<List<PurchaseResult>> getPurchases() {
    return _getUC.call();
  }

  Future<List<PurchaseResult>> restore() {
    return _restoreUC.call();
  }

  Future<void> acknowledge({required String purchaseToken}) {
    return _acknowledgeUC.call(purchaseToken: purchaseToken);
  }

  Future<void> consume({required String purchaseToken}) {
    return _consumeUC.call(purchaseToken: purchaseToken);
  }

  Future<void> finishPurchase({required String transactionId}) {
    return _repo.finishPurchase(transactionId: transactionId);
  }

  void _onPending() {
    _callback?.onPending();
    _state.move(PurchaseStatus.pending);
  }

  void _onPurchased(Map<String, dynamic> map) {
    final result = PurchaseResult.fromMap(map);

    _reconciler.add(result);

    _callback?.onPurchased(result);

    _callback?.onVerifyWaiting();

    _verifyWithBackend(result);

    _state.move(PurchaseStatus.purchased);
  }

  void _onFailed(Map<String, dynamic> map) {
    _mutex.unlock();

    final error = ErrorMapper.map(map["message"]);

    _retryQueue.add(
      RetryTask(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        task: () async {
          // retry callback safe layer
          _callback?.onFailed(error);
        },
      ),
    );

    _state.move(PurchaseStatus.failed);
  }

  void _onCancelled() {
    _mutex.unlock();

    _callback?.onCancelled();

    _state.move(PurchaseStatus.cancelled);
  }

  void _onRestored(Map<String, dynamic> map) {
    final rawList = map["data"] as List<dynamic>? ?? [];
    final list = rawList
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => PurchaseResult.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    _callback?.onRestored(list);
  }

  Future<void> _verifyWithBackend(PurchaseResult result) async {
    final backend = _backend;

    if (backend == null) {
      if (_config.requireBackendVerification) {
        _callback?.onFailed(
          const PurchaseError(
            code: PurchaseErrorCode.verificationFailed,
            message: "Backend verification client is required",
          ),
        );
        _state.move(PurchaseStatus.failed);
        _mutex.unlock();
        return;
      }

      await _completePurchase(result);
      return;
    }

    _state.move(PurchaseStatus.verifying);

    final ok = await backend
        .verify(
          purchaseToken: result.purchaseToken,
          productId: result.productId,
          orderId: result.orderId,
          platform: result.platform,
          rawPayload: result.raw,
        )
        .timeout(_config.verifyTimeout, onTimeout: () => false);

    if (ok) {
      await _completePurchase(result);
    } else {
      _callback?.onFailed(
        PurchaseError(
          code: PurchaseErrorCode.verificationFailed,
          message: "Backend verification failed",
        ),
      );

      _state.move(PurchaseStatus.failed);
      _mutex.unlock();
    }
  }

  Future<void> _completePurchase(PurchaseResult result) async {
    if (_config.autoFinishTransactions) {
      await _repo.finishPurchase(transactionId: result.transactionId);
    }

    _callback?.onCompleted(result);
    _state.move(PurchaseStatus.completed);
    _mutex.unlock();
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _mutex.unlock();
  }
}
