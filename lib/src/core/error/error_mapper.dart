import '../../../store_purchase_kit.dart';

class ErrorMapper {
  static PurchaseError map(dynamic message) {
    final msg = message.toString().toLowerCase();

    if (msg.contains("cancel")) {
      return PurchaseError(
        code: PurchaseErrorCode.cancelled,
        message: message.toString(),
      );
    }

    if (msg.contains("network")) {
      return PurchaseError(
        code: PurchaseErrorCode.network,
        message: message.toString(),
      );
    }

    if (msg.contains("timeout")) {
      return PurchaseError(
        code: PurchaseErrorCode.timeout,
        message: message.toString(),
      );
    }

    if (msg.contains("receipt")) {
      return PurchaseError(
        code: PurchaseErrorCode.receiptInvalid,
        message: message.toString(),
      );
    }

    return PurchaseError(
      code: PurchaseErrorCode.unknown,
      message: message.toString(),
    );
  }
}
