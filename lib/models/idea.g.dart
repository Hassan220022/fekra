// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'idea.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Idea _$IdeaFromJson(Map<String, dynamic> json) => Idea(
      id: json['id'] as String,
      title: json['title'] as String,
      transcript: json['transcript'] as String,
      summary: json['summary'] as String,
      prd: json['prd'] == null
          ? null
          : PRD.fromJson(json['prd'] as Map<String, dynamic>),
      implementationGuide: json['implementation_guide'] == null
          ? null
          : ImplementationGuide.fromJson(
              json['implementation_guide'] as Map<String, dynamic>),
      transcriptionResult: json['transcription_result'] == null
          ? null
          : TranscriptionResult.fromJson(
              json['transcription_result'] as Map<String, dynamic>),
      categoryIds: (json['category_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      audioFilePath: json['audio_file_path'] as String?,
      status: $enumDecodeNullable(_$IdeaStatusEnumMap, json['status']) ??
          IdeaStatus.draft,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userId: json['user_id'] as String,
    );

Map<String, dynamic> _$IdeaToJson(Idea instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'transcript': instance.transcript,
      'summary': instance.summary,
      'prd': instance.prd,
      'implementation_guide': instance.implementationGuide,
      'transcription_result': instance.transcriptionResult,
      'category_ids': instance.categoryIds,
      'audio_file_path': instance.audioFilePath,
      'status': _$IdeaStatusEnumMap[instance.status]!,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'user_id': instance.userId,
    };

const _$IdeaStatusEnumMap = {
  IdeaStatus.draft: 'draft',
  IdeaStatus.transcribing: 'transcribing',
  IdeaStatus.analyzing: 'analyzing',
  IdeaStatus.generating: 'generating',
  IdeaStatus.completed: 'completed',
  IdeaStatus.error: 'error',
};
