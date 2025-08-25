import 'package:logger/logger.dart';

class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      printTime: true,
    ),
  );

  static void debug(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  static void info(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  static void warning(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  static void verbose(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.v(message, error: error, stackTrace: stackTrace);
  }

  static void wtf(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.wtf(message, error: error, stackTrace: stackTrace);
  }

  // API istekleri için özel logging
  static void apiRequest(String method, String url, {Map<String, dynamic>? body, Map<String, String>? headers}) {
    _logger.i('🌐 API Request: $method $url', error: {
      'body': body,
      'headers': headers,
    });
  }

  static void apiResponse(String method, String url, int statusCode, {dynamic body}) {
    _logger.i('✅ API Response: $method $url - $statusCode', error: {
      'body': body,
    });
  }

  static void apiError(String method, String url, dynamic error) {
    _logger.e('❌ API Error: $method $url', error: error);
  }

  // Navigation için özel logging
  static void navigation(String from, String to, {Map<String, dynamic>? arguments}) {
    _logger.i('🧭 Navigation: $from → $to', error: {
      'arguments': arguments,
    });
  }

  // State management için özel logging
  static void stateChange(String provider, String action, {dynamic data}) {
    _logger.i('🔄 State Change: $provider.$action', error: {
      'data': data,
    });
  }

  // User actions için özel logging
  static void userAction(String action, {Map<String, dynamic>? data}) {
    _logger.i('👤 User Action: $action', error: {
      'data': data,
    });
  }

  // Performance için özel logging
  static void performance(String operation, Duration duration) {
    _logger.i('⚡ Performance: $operation took ${duration.inMilliseconds}ms');
  }
}
