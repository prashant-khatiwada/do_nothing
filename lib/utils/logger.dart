import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

class AppLogger {
  // Use simple printer in release mode, pretty printer in debug
  static final Logger _logger = Logger(
    printer: kDebugMode
          ? PrettyPrinter(
              methodCount: 1,
              errorMethodCount: 5,
              lineLength: 80,
              colors: true,
              printEmojis: true,
              dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
            )
          : SimplePrinter(
              colors: false,
              printTime: false,
            ),
    level: kDebugMode ? Level.debug : Level.warning, // Only warnings+ in release
  );

  static void d(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _logger.d(message, error: error, stackTrace: stackTrace);
    }
  }

  static void i(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      _logger.i(message, error: error, stackTrace: stackTrace);
    }
  }

  static void w(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  static void e(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}

