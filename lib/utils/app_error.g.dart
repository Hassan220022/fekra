// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppError _$AppErrorFromJson(Map<String, dynamic> json) => AppError(
      type: $enumDecode(_$ErrorTypeEnumMap, json['type']),
      message: json['message'] as String,
      details: json['details'] as String?,
      isRetryable: json['isRetryable'] as bool? ?? false,
      timestamp: DateTime.parse(json['timestamp'] as String),
      stackTrace: json['stackTrace'] as String?,
      context: json['context'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$AppErrorToJson(AppError instance) => <String, dynamic>{
      'type': _$ErrorTypeEnumMap[instance.type]!,
      'message': instance.message,
      'details': instance.details,
      'isRetryable': instance.isRetryable,
      'timestamp': instance.timestamp.toIso8601String(),
      'stackTrace': instance.stackTrace,
      'context': instance.context,
    };

const _$ErrorTypeEnumMap = {
  ErrorType.authentication: 'authentication',
  ErrorType.recording: 'recording',
  ErrorType.transcription: 'transcription',
  ErrorType.aiProcessing: 'ai_processing',
  ErrorType.network: 'network',
  ErrorType.storage: 'storage',
  ErrorType.unknown: 'unknown',
};
