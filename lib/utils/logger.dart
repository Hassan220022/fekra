import 'package:logging/logging.dart';

class AppLogger {
  static final Logger _logger = Logger('Fekra');
  
  static void init() {
    Logger.root.level = Level.ALL;
    Logger.root.onRecord.listen((record) {
      print('${record.level.name}: ${record.time}: ${record.message}');
      if (record.error != null) {
        print('Error: ${record.error}');
      }
      if (record.stackTrace != null) {
        print('Stack trace: ${record.stackTrace}');
      }
    });
  }
  
  static void debug(String message) {
    _logger.fine(message);
  }
  
  static void info(String message) {
    _logger.info(message);
  }
  
  static void warning(String message) {
    _logger.warning(message);
  }
  
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.severe(message, error, stackTrace);
  }
  
  static void logApiCall(String endpoint, String method, {Map<String, dynamic>? data}) {
    _logger.info('API Call: $method $endpoint ${data != null ? 'with data: $data' : ''}');
  }
  
  static void logApiResponse(String endpoint, int statusCode, {String? response}) {
    _logger.info('API Response: $endpoint - Status: $statusCode ${response != null ? '- Response: $response' : ''}');
  }
  
  static void logUserAction(String action, {Map<String, dynamic>? context}) {
    _logger.info('User Action: $action ${context != null ? '- Context: $context' : ''}');
  }
}