// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prd.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PRD _$PRDFromJson(Map<String, dynamic> json) => PRD(
      id: json['id'] as String,
      title: json['title'] as String,
      objectives: json['objectives'] as String,
      problemStatement: json['problemStatement'] as String,
      targetAudience: json['targetAudience'] as String,
      keyFeatures: (json['keyFeatures'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      userStories: (json['userStories'] as List<dynamic>)
          .map((e) => UserStory.fromJson(e as Map<String, dynamic>))
          .toList(),
      functionalRequirements: (json['functionalRequirements'] as List<dynamic>)
          .map((e) => FunctionalRequirement.fromJson(e as Map<String, dynamic>))
          .toList(),
      successMetrics: (json['successMetrics'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      technicalConsiderations:
          json['technicalConsiderations'] as Map<String, dynamic>,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$PRDToJson(PRD instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'objectives': instance.objectives,
      'problemStatement': instance.problemStatement,
      'targetAudience': instance.targetAudience,
      'keyFeatures': instance.keyFeatures,
      'userStories': instance.userStories,
      'functionalRequirements': instance.functionalRequirements,
      'successMetrics': instance.successMetrics,
      'technicalConsiderations': instance.technicalConsiderations,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
