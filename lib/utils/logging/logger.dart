import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// App logger. Use this instead of print(); debug logs are dropped in release builds.
class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(methodCount: 0, errorMethodCount: 5),
    level: kReleaseMode ? Level.warning : Level.debug,
  );

  static void debug(String message) => _logger.d(message);

  static void info(String message) => _logger.i(message);

  static void warning(String message, [Object? error]) =>
      _logger.w(message, error: error);

  static void error(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.e(
        message,
        error: error,
        stackTrace: stackTrace ?? StackTrace.current,
      );
}
