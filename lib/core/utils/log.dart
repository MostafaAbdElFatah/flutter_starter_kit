import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../../features/environments_dev/data/storage/environment_config_service.dart';
import '../di/injection.dart' as di;

/// Centralized logging utility gated on debug mode and non-production flavors.
///
/// Wraps `package:logger` so formatted messages only emit when [shouldDebug]
/// evaluates to `true`.
///
/// Example usage:
/// ```dart
/// Log.info('Loaded items successfully');
/// ```
class Log {
  // Private constructor to prevent instantiation.
  Log._();

  static final _logger = Logger(
    printer: PrettyPrinter(colors: true, printEmojis: true),
  );

  /// Test hook that silences all log output when set to `true`.
  static bool overrideShouldDebugForTests = false;

  /// Whether log output is active in the current build and environment.
  static bool get shouldDebug {
    if (overrideShouldDebugForTests) return false;
    if (!di.isRegistered<EnvironmentConfigService>()) return kDebugMode;
    final currentEnvironment = di.environmentConfigService.currentEnvironment;
    return kDebugMode && !currentEnvironment.isProd;
  }

  /// Logs a fine-grained trace [message] in debug mode.
  static void trace(String message) {
    if (shouldDebug) _logger.d('[TRACE] $message');
  }

  /// Logs a debug [message] in debug mode.
  static void debug(String message) {
    if (shouldDebug) _logger.d('[DEBUG] $message');
  }

  /// Logs an informational [message] in debug mode.
  static void info(String message) {
    if (shouldDebug) _logger.i('[INFO] $message');
  }

  /// Logs a warning [message] in debug mode.
  static void warning(String message) {
    if (shouldDebug) _logger.w('[WARNING] $message');
  }

  /// Logs an error [message] with optional [error] and [stackTrace].
  static void error(Object? message, {Object? error, StackTrace? stackTrace}) {
    if (shouldDebug) {
      _logger.e(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Logs a fatal error [message] with optional [error] and [stackTrace].
  static void fatalError(
    Object? message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (shouldDebug) {
      _logger.f(message, error: error, stackTrace: stackTrace);
    }
  }
}
