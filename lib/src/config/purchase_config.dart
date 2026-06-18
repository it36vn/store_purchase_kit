import '../model/purchase_environment.dart';
import '../core/hardening/backend_verification_client.dart';

class PurchaseConfig {
  final bool enableLogger;

  final bool enableAnalytics;

  final bool enableRetryQueue;

  final bool enableSecurityCheck;

  final PurchaseEnvironment environment;

  final Duration purchaseTimeout;

  final Duration verifyTimeout;

  final BackendVerificationClient? backendVerificationClient;

  final bool requireBackendVerification;

  final bool autoFinishTransactions;

  const PurchaseConfig({
    required this.enableLogger,
    required this.enableAnalytics,
    required this.enableRetryQueue,
    required this.enableSecurityCheck,
    required this.environment,
    required this.purchaseTimeout,
    required this.verifyTimeout,
    this.backendVerificationClient,
    this.requireBackendVerification = true,
    this.autoFinishTransactions = true,
  });

  const PurchaseConfig.production({
    this.backendVerificationClient,
    this.requireBackendVerification = true,
    this.autoFinishTransactions = true,
  }) : enableLogger = false,
       enableAnalytics = true,
       enableRetryQueue = true,
       enableSecurityCheck = true,
       environment = PurchaseEnvironment.production,
       purchaseTimeout = const Duration(seconds: 90),
       verifyTimeout = const Duration(seconds: 30);

  const PurchaseConfig.sandbox({
    this.backendVerificationClient,
    this.requireBackendVerification = true,
    this.autoFinishTransactions = true,
  }) : enableLogger = true,
       enableAnalytics = false,
       enableRetryQueue = true,
       enableSecurityCheck = true,
       environment = PurchaseEnvironment.sandbox,
       purchaseTimeout = const Duration(seconds: 90),
       verifyTimeout = const Duration(seconds: 30);
}
