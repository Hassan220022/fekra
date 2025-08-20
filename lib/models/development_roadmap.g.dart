// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'development_roadmap.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DevelopmentRoadmap _$DevelopmentRoadmapFromJson(Map<String, dynamic> json) =>
    DevelopmentRoadmap(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      milestones: (json['milestones'] as List<dynamic>)
          .map((e) => Milestone.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalEstimatedDuration: Duration(
          microseconds: (json['totalEstimatedDuration'] as num).toInt()),
      startDate: json['startDate'] == null
          ? null
          : DateTime.parse(json['startDate'] as String),
      endDate: json['endDate'] == null
          ? null
          : DateTime.parse(json['endDate'] as String),
      assumptions: json['assumptions'] as Map<String, dynamic>? ?? const {},
      risks:
          (json['risks'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
    );

Map<String, dynamic> _$DevelopmentRoadmapToJson(DevelopmentRoadmap instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'milestones': instance.milestones,
      'totalEstimatedDuration': instance.totalEstimatedDuration.inMicroseconds,
      'startDate': instance.startDate?.toIso8601String(),
      'endDate': instance.endDate?.toIso8601String(),
      'assumptions': instance.assumptions,
      'risks': instance.risks,
    };
