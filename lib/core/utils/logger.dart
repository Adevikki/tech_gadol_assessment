import 'package:flutter/foundation.dart';

/// Simple logger for debugging
class AppLogger {
  static void debug(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('[DEBUG] $message');
      if (error != null) print('[ERROR] $error');
      if (stackTrace != null) print('[STACK] $stackTrace');
    }
  }

  static void info(String message) {
    if (kDebugMode) {
      print('[INFO] $message');
    }
  }

  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('[ERROR] $message');
      if (error != null) print('[EXCEPTION] $error');
      if (stackTrace != null) print('[STACK] $stackTrace');
    }
  }

  static void warning(String message) {
    if (kDebugMode) {
      print('[WARNING] $message');
    }
  }
}
