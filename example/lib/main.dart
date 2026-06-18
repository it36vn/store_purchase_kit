import 'package:flutter/material.dart';
import 'package:store_purchase_kit/store_purchase_kit.dart';

import 'backend_client.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> implements PurchaseCallback {
  @override
  void initState() {
    super.initState();

    StorePurchase.instance.initialize(
      config: PurchaseConfig.production(
        backendVerificationClient: MyBackendClient(),
      ),
      callback: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              StorePurchase.instance.purchase(
                productId: "vip_month",
                orderId: "ORDER_001",
                userId: "USER_001",
              );
            },
            child: const Text("Buy VIP"),
          ),
        ),
      ),
    );
  }

  @override
  void onCancelled() {
    debugPrint("cancelled");
  }

  @override
  void onCompleted(PurchaseResult result) {
    debugPrint("completed: ${result.transactionId}");
  }

  @override
  void onFailed(PurchaseError error) {
    debugPrint("failed: ${error.message}");
  }

  @override
  void onLoading() {}

  @override
  void onPending() {}

  @override
  void onPurchased(PurchaseResult result) {}

  @override
  void onRestored(List<PurchaseResult> result) {}

  @override
  void onVerifyWaiting() {}
}
