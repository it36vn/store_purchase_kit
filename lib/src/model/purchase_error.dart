import 'error_code.dart';

class PurchaseError {
  final PurchaseErrorCode code;

  final String message;

  final Object? exception;

  const PurchaseError({
    required this.code,

    required this.message,

    this.exception,
  });
}
