import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_error.dart';
import 'logger.dart';

class ErrorHandler {
  static void handleError(AppError error, {BuildContext? context}) {
    // Log the error
    AppLogger.error(
      'Error occurred: ${error.message}',
      error,
      error.stackTrace != null ? StackTrace.fromString(error.stackTrace!) : null,
    );

    // Show user-friendly message if context is available
    if (context != null) {
      _showErrorToUser(context, error);
    }

    // Report to crash analytics (placeholder for future implementation)
    _reportToCrashAnalytics(error);
  }

  static void _showErrorToUser(BuildContext context, AppError error) {
    final messenger = ScaffoldMessenger.of(context);
    
    messenger.showSnackBar(
      SnackBar(
        content: Text(error.userFriendlyMessage),
        backgroundColor: Theme.of(context).colorScheme.error,
        action: error.isRetryable
            ? SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () {
                  // Retry logic will be implemented by the calling code
                  AppLogger.info('User requested retry for error: ${error.type}');
                },
              )
            : null,
        duration: Duration(seconds: error.isRetryable ? 6 : 4),
      ),
    );
  }

  static void _reportToCrashAnalytics(AppError error) {
    // TODO: Implement crash analytics reporting
    // This could be Firebase Crashlytics, Sentry, or another service
    AppLogger.info('Error reported to analytics: ${error.type} - ${error.message}');
  }

  static AppError handleException(dynamic exception, StackTrace stackTrace) {
    AppError error;

    if (exception is AppError) {
      return exception;
    } else if (exception is PlatformException) {
      error = _handlePlatformException(exception);
    } else if (exception is FormatException) {
      error = AppError.unknown(
        message: 'Data format error',
        details: exception.message,
        stackTrace: stackTrace.toString(),
      );
    } else if (exception is TimeoutException) {
      error = AppError.network(
        message: 'Request timed out',
        details: exception.toString(),
      );
    } else {
      error = AppError.unknown(
        message: 'Unexpected error occurred',
        details: exception.toString(),
        stackTrace: stackTrace.toString(),
      );
    }

    return error;
  }

  static AppError _handlePlatformException(PlatformException exception) {
    switch (exception.code) {
      case 'PERMISSION_DENIED':
        return AppError.recording(
          message: 'Microphone permission denied',
          details: exception.message,
          isRetryable: false,
        );
      case 'AUDIO_SESSION_ERROR':
        return AppError.recording(
          message: 'Audio session error',
          details: exception.message,
        );
      case 'NETWORK_ERROR':
        return AppError.network(
          message: 'Network connection failed',
          details: exception.message,
        );
      case 'STORAGE_ERROR':
        return AppError.storage(
          message: 'Storage operation failed',
          details: exception.message,
        );
      default:
        return AppError.unknown(
          message: 'Platform error: ${exception.code}',
          details: exception.message,
        );
    }
  }

  static void showErrorDialog(BuildContext context, AppError error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_getErrorTitle(error.type)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(error.userFriendlyMessage),
            if (error.details != null) ...[
              const SizedBox(height: 8),
              Text(
                'Details: ${error.details}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
          if (error.isRetryable)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Retry logic will be implemented by the calling code
              },
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }

  static String _getErrorTitle(ErrorType type) {
    switch (type) {
      case ErrorType.authentication:
        return 'Authentication Error';
      case ErrorType.recording:
        return 'Recording Error';
      case ErrorType.transcription:
        return 'Transcription Error';
      case ErrorType.aiProcessing:
        return 'AI Processing Error';
      case ErrorType.network:
        return 'Network Error';
      case ErrorType.storage:
        return 'Storage Error';
      case ErrorType.unknown:
        return 'Unexpected Error';
    }
  }
}

class TimeoutException implements Exception {
  final String message;
  const TimeoutException(this.message);

  @override
  String toString() => 'TimeoutException: $message';
}