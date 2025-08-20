// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'milestone.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Milestone _$MilestoneFromJson(Map<String, dynamic> json) => Milestone(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      deliverables: (json['deliverables'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      estimatedDuration:
          Duration(microseconds: (json['estimatedDuration'] as num).toInt()),
      dependencies: (json['dependencies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      status: $enumDecodeNullable(_$MilestoneStatusEnumMap, json['status']) ??
          MilestoneStatus.notStarted,
      startDate: json['startDate'] == null
          ? null
          : DateTime.parse(json['startDate'] as String),
      endDate: json['endDate'] == null
          ? null
          : DateTime.parse(json['endDate'] as String),
    );

Map<String, dynamic> _$MilestoneToJson(Milestone instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'deliverables': instance.deliverables,
      'estimatedDuration': instance.estimatedDuration.inMicroseconds,
      'dependencies': instance.dependencies,
      'status': _$MilestoneStatusEnumMap[instance.status]!,
      'startDate': instance.startDate?.toIso8601String(),
      'endDate': instance.endDate?.toIso8601String(),
    };

const _$MilestoneStatusEnumMap = {
  MilestoneStatus.notStarted: 'not_started',
  MilestoneStatus.inProgress: 'in_progress',
  MilestoneStatus.completed: 'completed',
  MilestoneStatus.blocked: 'blocked',
  MilestoneStatus.cancelled: 'cancelled',
};
