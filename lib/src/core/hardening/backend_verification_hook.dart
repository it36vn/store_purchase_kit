import 'backend_verification_client.dart';

class BackendVerificationHook {
  final BackendVerificationClient client;

  BackendVerificationHook({required this.client});

  Future<bool> verify({
    required String purchaseToken,
    required String productId,
    required String orderId,
    required String platform,
    Map<String, dynamic>? rawPayload,
  }) async {
    try {
      return await client.verifyPurchase(
        purchaseToken: purchaseToken,
        productId: productId,
        orderId: orderId,
        platform: platform,
        rawPayload: rawPayload,
      );
    } catch (_) {
      return false;
    }
  }
}
