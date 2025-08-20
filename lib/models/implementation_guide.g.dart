// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'implementation_guide.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ImplementationGuide _$ImplementationGuideFromJson(Map<String, dynamic> json) =>
    ImplementationGuide(
      id: json['id'] as String,
      title: json['title'] as String,
      overview: json['overview'] as String,
      architecture: TechnicalArchitecture.fromJson(
          json['architecture'] as Map<String, dynamic>),
      recommendedFrameworks: (json['recommendedFrameworks'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      recommendedLibraries: (json['recommendedLibraries'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      roadmap:
          DevelopmentRoadmap.fromJson(json['roadmap'] as Map<String, dynamic>),
      milestones: (json['milestones'] as List<dynamic>)
          .map((e) => Milestone.fromJson(e as Map<String, dynamic>))
          .toList(),
      bestPractices: json['bestPractices'] as Map<String, dynamic>,
      testingStrategy: (json['testingStrategy'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      deploymentConsiderations:
          json['deploymentConsiderations'] as Map<String, dynamic>,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ImplementationGuideToJson(
        ImplementationGuide instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'overview': instance.overview,
      'architecture': instance.architecture,
      'recommendedFrameworks': instance.recommendedFrameworks,
      'recommendedLibraries': instance.recommendedLibraries,
      'roadmap': instance.roadmap,
      'milestones': instance.milestones,
      'bestPractices': instance.bestPractices,
      'testingStrategy': instance.testingStrategy,
      'deploymentConsiderations': instance.deploymentConsiderations,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
