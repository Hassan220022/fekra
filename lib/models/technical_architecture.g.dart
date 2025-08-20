// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'technical_architecture.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TechnicalArchitecture _$TechnicalArchitectureFromJson(
        Map<String, dynamic> json) =>
    TechnicalArchitecture(
      id: json['id'] as String,
      overview: json['overview'] as String,
      components: (json['components'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      technologies: Map<String, String>.from(json['technologies'] as Map),
      patterns:
          (json['patterns'] as List<dynamic>).map((e) => e as String).toList(),
      infrastructure: json['infrastructure'] as Map<String, dynamic>,
      securityConsiderations: (json['securityConsiderations'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      scalabilityConsiderations:
          (json['scalabilityConsiderations'] as List<dynamic>)
              .map((e) => e as String)
              .toList(),
    );

Map<String, dynamic> _$TechnicalArchitectureToJson(
        TechnicalArchitecture instance) =>
    <String, dynamic>{
      'id': instance.id,
      'overview': instance.overview,
      'components': instance.components,
      'technologies': instance.technologies,
      'patterns': instance.patterns,
      'infrastructure': instance.infrastructure,
      'securityConsiderations': instance.securityConsiderations,
      'scalabilityConsiderations': instance.scalabilityConsiderations,
    };
