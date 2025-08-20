// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_story.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserStory _$UserStoryFromJson(Map<String, dynamic> json) => UserStory(
      id: json['id'] as String,
      role: json['role'] as String,
      feature: json['feature'] as String,
      benefit: json['benefit'] as String,
      acceptanceCriteria: (json['acceptanceCriteria'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      priority: $enumDecode(_$PriorityEnumMap, json['priority']),
    );

Map<String, dynamic> _$UserStoryToJson(UserStory instance) => <String, dynamic>{
      'id': instance.id,
      'role': instance.role,
      'feature': instance.feature,
      'benefit': instance.benefit,
      'acceptanceCriteria': instance.acceptanceCriteria,
      'priority': _$PriorityEnumMap[instance.priority]!,
    };

const _$PriorityEnumMap = {
  Priority.low: 'low',
  Priority.medium: 'medium',
  Priority.high: 'high',
  Priority.critical: 'critical',
};
