import '../../model/purchase_environment.dart';

class PurchaseSession {
  final String sessionId;
  final PurchaseEnvironment environment;
  final DateTime createdAt;

  const PurchaseSession({
    required this.sessionId,
    required this.environment,
    required this.createdAt,
  });
}
