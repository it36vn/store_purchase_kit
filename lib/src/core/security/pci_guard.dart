class PCIGuard {
  static String sanitize(String input) {
    if (input.isEmpty) return "";

    // remove sensitive patterns
    return input.replaceAll(
      RegExp(r"card|cvv|token", caseSensitive: false),
      "***",
    );
  }

  static bool allowLog(String message) {
    final lower = message.toLowerCase();

    if (lower.contains("receipt")) return false;
    if (lower.contains("token")) return false;

    return true;
  }
}
