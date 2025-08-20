// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transcription_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TranscriptionResult _$TranscriptionResultFromJson(Map<String, dynamic> json) =>
    TranscriptionResult(
      text: json['text'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      duration: Duration(microseconds: (json['duration'] as num).toInt()),
      isSuccess: json['isSuccess'] as bool,
      errorMessage: json['errorMessage'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$TranscriptionResultToJson(
        TranscriptionResult instance) =>
    <String, dynamic>{
      'text': instance.text,
      'confidence': instance.confidence,
      'duration': instance.duration.inMicroseconds,
      'isSuccess': instance.isSuccess,
      'errorMessage': instance.errorMessage,
      'timestamp': instance.timestamp.toIso8601String(),
    };
