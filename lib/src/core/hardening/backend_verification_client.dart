abstract class BackendVerificationClient {
  Future<bool> verifyPurchase({
    required String purchaseToken,
    required String productId,
    required String orderId,
    required String platform,
    required Map<String, dynamic>? rawPayload,
  });
}
