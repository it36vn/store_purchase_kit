import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:store_purchase_kit/store_purchase_kit.dart';

class MyBackendClient implements BackendVerificationClient {
  @override
  Future<bool> verifyPurchase({
    required String purchaseToken,
    required String productId,
    required String orderId,
    required String platform,
    required Map<String, dynamic>? rawPayload,
  }) async {
    final response = await http.post(
      Uri.parse("https://api.yourserver.com/verify"),
      headers: {"content-type": "application/json"},
      body: jsonEncode({
        "purchaseToken": purchaseToken,
        "productId": productId,
        "orderId": orderId,
        "platform": platform,
        "raw": rawPayload,
      }),
    );

    return response.statusCode == 200;
  }
}
