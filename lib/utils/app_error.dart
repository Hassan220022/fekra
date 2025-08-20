import 'package:json_annotation/json_annotation.dart';

part 'app_error.g.dart';

@JsonSerializable()
class AppError implements Exception {
  final ErrorType type;
  final String message;
  final String? details;
  final bool isRetryable;
  final DateTime timestamp;
  final String? stackTrace;
  final Map<String, dynamic>? context;

  const AppError({
    required this.type,
    required this.message,
    this.details,
    this.isRetryable = false,
    required this.timestamp,
    this.stackTrace,
    this.context,
  });

  factory AppError.authentication({
    required String message,
    String? details,
    Map<String, dynamic>? context,
  }) {
    return AppError(
      type: ErrorType.authentication,
      message: message,
      details: details,
      isRetryable: true,
      timestamp: DateTime.now(),
      context: context,
    );
  }

  factory AppError.recording({
    required String message,
    String? details,
    bool isRetryable = true,
    Map<String, dynamic>? context,
  }) {
    return AppError(
      type: ErrorType.recording,
      message: message,
      details: details,
      isRetryable: isRetryable,
      timestamp: DateTime.now(),
      context: context,
    );
  }

  factory AppError.transcription({
    required String message,
    String? details,
    bool isRetryable = true,
    Map<String, dynamic>? context,
  }) {
    return AppError(
      type: ErrorType.transcription,
      message: message,
      details: details,
      isRetryable: isRetryable,
      timestamp: DateTime.now(),
      context: context,
    );
  }

  factory AppError.aiProcessing({
    required String message,
    String? details,
    bool isRetryable = true,
    Map<String, dynamic>? context,
  }) {
    return AppError(
      type: ErrorType.aiProcessing,
      message: message,
      details: details,
      isRetryable: isRetryable,
      timestamp: DateTime.now(),
      context: context,
    );
  }

  factory AppError.network({
    required String message,
    String? details,
    bool isRetryable = true,
    Map<String, dynamic>? context,
  }) {
    return AppError(
      type: ErrorType.network,
      message: message,
      details: details,
      isRetryable: isRetryable,
      timestamp: DateTime.now(),
      context: context,
    );
  }

  factory AppError.storage({
    required String message,
    String? details,
    bool isRetryable = false,
    Map<String, dynamic>? context,
  }) {
    return AppError(
      type: ErrorType.storage,
      message: message,
      details: details,
      isRetryable: isRetryable,
      timestamp: DateTime.now(),
      context: context,
    );
  }

  factory AppError.unknown({
    required String message,
    String? details,
    String? stackTrace,
    Map<String, dynamic>? context,
  }) {
    return AppError(
      type: ErrorType.unknown,
      message: message,
      details: details,
      isRetryable: false,
      timestamp: DateTime.now(),
      stackTrace: stackTrace,
      context: context,
    );
  }

  factory AppError.fromJson(Map<String, dynamic> json) =>
      _$AppErrorFromJson(json);

  Map<String, dynamic> toJson() => _$AppErrorToJson(this);

  String get userFriendlyMessage {
    switch (type) {
      case ErrorType.authentication:
        return 'Authentication failed. Please try signing in again.';
      case ErrorType.recording:
        return 'Recording failed. Please check your microphone permissions and try again.';
      case ErrorType.transcription:
        return 'Transcription failed. Please try recording again with clearer audio.';
      case ErrorType.aiProcessing:
        return 'AI processing failed. Please try again in a moment.';
      case ErrorType.network:
        return 'Network error. Please check your internet connection and try again.';
      case ErrorType.storage:
        return 'Storage error. Please check your device storage and try again.';
      case ErrorType.unknown:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  @override
  String toString() {
    return 'AppError(type: $type, message: $message, isRetryable: $isRetryable)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppError &&
        other.type == type &&
        other.message == message &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return type.hashCode ^ message.hashCode ^ timestamp.hashCode;
  }
}

enum ErrorType {
  @JsonValue('authentication')
  authentication,
  @JsonValue('recording')
  recording,
  @JsonValue('transcription')
  transcription,
  @JsonValue('ai_processing')
  aiProcessing,
  @JsonValue('network')
  network,
  @JsonValue('storage')
  storage,
  @JsonValue('unknown')
  unknown,
}