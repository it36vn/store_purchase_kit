import '../model/purchase_error.dart';
import '../model/purchase_result.dart';

abstract interface class PurchaseCallback {
  void onLoading();

  void onPending();

  void onPurchased(PurchaseResult result);

  void onVerifyWaiting();

  void onCompleted(PurchaseResult result);

  void onCancelled();

  void onFailed(PurchaseError error);

  void onRestored(List<PurchaseResult> result);
}
