abstract final class SecurityGuard {
  static bool validateReceipt(String receipt) {
    if (receipt.isEmpty) {
      return false;
    }

    return true;
  }

  static bool validatePurchaseToken(String token) {
    if (token.isEmpty) {
      return false;
    }

    return true;
  }

  static bool validateSignature(String signature) {
    if (signature.isEmpty) {
      return false;
    }

    return true;
  }
}
