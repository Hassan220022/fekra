import 'package:json_annotation/json_annotation.dart';
import 'prd.dart';
import 'implementation_guide.dart';
import 'transcription_result.dart';

part 'idea.g.dart';

@JsonSerializable()
class Idea {
  final String id;
  final String title;
  final String transcript;
  final String summary;
  final PRD? prd;
  @JsonKey(name: 'implementation_guide')
  final ImplementationGuide? implementationGuide;
  @JsonKey(name: 'transcription_result')
  final TranscriptionResult? transcriptionResult;
  @JsonKey(name: 'category_ids')
  final List<String> categoryIds;
  @JsonKey(name: 'audio_file_path')
  final String? audioFilePath;
  final IdeaStatus status;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  @JsonKey(name: 'user_id')
  final String userId;

  const Idea({
    required this.id,
    required this.title,
    required this.transcript,
    required this.summary,
    this.prd,
    this.implementationGuide,
    this.transcriptionResult,
    this.categoryIds = const [],
    this.audioFilePath,
    this.status = IdeaStatus.draft,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
  });

  factory Idea.fromJson(Map<String, dynamic> json) => _$IdeaFromJson(json);

  Map<String, dynamic> toJson() => _$IdeaToJson(this);

  Idea copyWith({
    String? id,
    String? title,
    String? transcript,
    String? summary,
    PRD? prd,
    ImplementationGuide? implementationGuide,
    TranscriptionResult? transcriptionResult,
    List<String>? categoryIds,
    String? audioFilePath,
    IdeaStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
  }) {
    return Idea(
      id: id ?? this.id,
      title: title ?? this.title,
      transcript: transcript ?? this.transcript,
      summary: summary ?? this.summary,
      prd: prd ?? this.prd,
      implementationGuide: implementationGuide ?? this.implementationGuide,
      transcriptionResult: transcriptionResult ?? this.transcriptionResult,
      categoryIds: categoryIds ?? this.categoryIds,
      audioFilePath: audioFilePath ?? this.audioFilePath,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      userId: userId ?? this.userId,
    );
  }

  bool get hasAudio => audioFilePath != null && audioFilePath!.isNotEmpty;
  bool get hasPRD => prd != null;
  bool get hasImplementationGuide => implementationGuide != null;
  bool get isComplete => hasPRD && hasImplementationGuide;
  bool get hasCategories => categoryIds.isNotEmpty;
  
  int get wordCount => transcript.split(' ').length;
  Duration get estimatedReadingTime => Duration(minutes: (wordCount / 200).ceil());

  String get statusDisplayName {
    switch (status) {
      case IdeaStatus.draft:
        return 'Draft';
      case IdeaStatus.transcribing:
        return 'Transcribing';
      case IdeaStatus.analyzing:
        return 'Analyzing';
      case IdeaStatus.generating:
        return 'Generating';
      case IdeaStatus.completed:
        return 'Completed';
      case IdeaStatus.error:
        return 'Error';
    }
  }

  @override
  String toString() => 'Idea(title: $title, status: $status)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Idea &&
        other.id == id &&
        other.title == title &&
        other.transcript == transcript;
  }

  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode ^ transcript.hashCode;
  }
}

enum IdeaStatus {
  @JsonValue('draft')
  draft,
  @JsonValue('transcribing')
  transcribing,
  @JsonValue('analyzing')
  analyzing,
  @JsonValue('generating')
  generating,
  @JsonValue('completed')
  completed,
  @JsonValue('error')
  error,
}