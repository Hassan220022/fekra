import 'package:json_annotation/json_annotation.dart';
import 'milestone.dart';

part 'development_roadmap.g.dart';

@JsonSerializable()
class DevelopmentRoadmap {
  final String id;
  final String title;
  final String description;
  final List<Milestone> milestones;
  final Duration totalEstimatedDuration;
  final DateTime? startDate;
  final DateTime? endDate;
  final Map<String, dynamic> assumptions;
  final List<String> risks;

  const DevelopmentRoadmap({
    required this.id,
    required this.title,
    required this.description,
    required this.milestones,
    required this.totalEstimatedDuration,
    this.startDate,
    this.endDate,
    this.assumptions = const {},
    this.risks = const [],
  });

  factory DevelopmentRoadmap.fromJson(Map<String, dynamic> json) =>
      _$DevelopmentRoadmapFromJson(json);

  Map<String, dynamic> toJson() => _$DevelopmentRoadmapToJson(this);

  DevelopmentRoadmap copyWith({
    String? id,
    String? title,
    String? description,
    List<Milestone>? milestones,
    Duration? totalEstimatedDuration,
    DateTime? startDate,
    DateTime? endDate,
    Map<String, dynamic>? assumptions,
    List<String>? risks,
  }) {
    return DevelopmentRoadmap(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      milestones: milestones ?? this.milestones,
      totalEstimatedDuration: totalEstimatedDuration ?? this.totalEstimatedDuration,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      assumptions: assumptions ?? this.assumptions,
      risks: risks ?? this.risks,
    );
  }

  int get completedMilestones => 
      milestones.where((m) => m.isCompleted).length;
  
  int get inProgressMilestones => 
      milestones.where((m) => m.isInProgress).length;
  
  int get blockedMilestones => 
      milestones.where((m) => m.isBlocked).length;

  double get progressPercentage {
    if (milestones.isEmpty) return 0.0;
    return (completedMilestones / milestones.length) * 100;
  }

  String get totalEstimatedDurationText {
    final days = totalEstimatedDuration.inDays;
    final weeks = (days / 7).floor();
    final months = (days / 30).floor();
    
    if (months > 0) {
      return '$months months';
    } else if (weeks > 0) {
      return '$weeks weeks';
    } else {
      return '$days days';
    }
  }

  @override
  String toString() => 'DevelopmentRoadmap(title: $title, milestones: ${milestones.length})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DevelopmentRoadmap &&
        other.id == id &&
        other.title == title &&
        other.description == description;
  }

  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode ^ description.hashCode;
  }
}