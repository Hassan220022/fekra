import 'package:json_annotation/json_annotation.dart';

part 'transcription_result.g.dart';

@JsonSerializable()
class TranscriptionResult {
  final String text;
  final double confidence;
  final Duration duration;
  final bool isSuccess;
  final String? errorMessage;
  final DateTime timestamp;

  const TranscriptionResult({
    required this.text,
    required this.confidence,
    required this.duration,
    required this.isSuccess,
    this.errorMessage,
    required this.timestamp,
  });

  factory TranscriptionResult.success({
    required String text,
    required double confidence,
    required Duration duration,
  }) {
    return TranscriptionResult(
      text: text,
      confidence: confidence,
      duration: duration,
      isSuccess: true,
      timestamp: DateTime.now(),
    );
  }

  factory TranscriptionResult.failure({
    required String errorMessage,
    Duration? duration,
  }) {
    return TranscriptionResult(
      text: '',
      confidence: 0.0,
      duration: duration ?? Duration.zero,
      isSuccess: false,
      errorMessage: errorMessage,
      timestamp: DateTime.now(),
    );
  }

  factory TranscriptionResult.fromJson(Map<String, dynamic> json) =>
      _$TranscriptionResultFromJson(json);

  Map<String, dynamic> toJson() => _$TranscriptionResultToJson(this);

  bool get hasError => !isSuccess && errorMessage != null;
  bool get isHighConfidence => confidence >= 0.8;
  bool get isLowConfidence => confidence < 0.5;

  @override
  String toString() {
    return 'TranscriptionResult(text: $text, confidence: $confidence, isSuccess: $isSuccess)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TranscriptionResult &&
        other.text == text &&
        other.confidence == confidence &&
        other.duration == duration &&
        other.isSuccess == isSuccess &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode {
    return text.hashCode ^
        confidence.hashCode ^
        duration.hashCode ^
        isSuccess.hashCode ^
        errorMessage.hashCode;
  }
}