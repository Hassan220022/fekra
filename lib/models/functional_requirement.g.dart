// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'functional_requirement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FunctionalRequirement _$FunctionalRequirementFromJson(
        Map<String, dynamic> json) =>
    FunctionalRequirement(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      acceptanceCriteria: (json['acceptanceCriteria'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      type: $enumDecode(_$RequirementTypeEnumMap, json['type']),
      priority: $enumDecode(_$PriorityEnumMap, json['priority']),
      dependencies: (json['dependencies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$FunctionalRequirementToJson(
        FunctionalRequirement instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'acceptanceCriteria': instance.acceptanceCriteria,
      'type': _$RequirementTypeEnumMap[instance.type]!,
      'priority': _$PriorityEnumMap[instance.priority]!,
      'dependencies': instance.dependencies,
    };

const _$RequirementTypeEnumMap = {
  RequirementType.functional: 'functional',
  RequirementType.nonFunctional: 'non_functional',
  RequirementType.business: 'business',
  RequirementType.technical: 'technical',
};

const _$PriorityEnumMap = {
  Priority.low: 'low',
  Priority.medium: 'medium',
  Priority.high: 'high',
  Priority.critical: 'critical',
};
