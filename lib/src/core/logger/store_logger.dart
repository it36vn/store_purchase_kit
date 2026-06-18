import 'package:flutter/foundation.dart';

import 'logger_level.dart';
import '../security/pci_guard.dart';

abstract final class StoreLogger {
  static bool _enable = false;

  static void enable() {
    _enable = true;
  }

  static void disable() {
    _enable = false;
  }

  static void log(LoggerLevel level, String message) {
    if (!_enable) return;

    if (!PCIGuard.allowLog(message)) return;

    final safe = PCIGuard.sanitize(message);

    final now = DateTime.now();

    debugPrint("[${level.name}] $now : $safe");
  }

  static void security(String message) {
    log(LoggerLevel.security, message);
  }

  static void error(String message) {
    log(LoggerLevel.error, message);
  }

  static void info(String message) {
    log(LoggerLevel.info, message);
  }
}
