import 'package:json_annotation/json_annotation.dart';
import 'shared_enums.dart';

part 'milestone.g.dart';

@JsonSerializable()
class Milestone {
  final String id;
  final String title;
  final String description;
  final List<String> deliverables;
  final Duration estimatedDuration;
  final List<String> dependencies;
  final MilestoneStatus status;
  final DateTime? startDate;
  final DateTime? endDate;

  const Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.deliverables,
    required this.estimatedDuration,
    this.dependencies = const [],
    this.status = MilestoneStatus.notStarted,
    this.startDate,
    this.endDate,
  });

  factory Milestone.fromJson(Map<String, dynamic> json) =>
      _$MilestoneFromJson(json);

  Map<String, dynamic> toJson() => _$MilestoneToJson(this);

  Milestone copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? deliverables,
    Duration? estimatedDuration,
    List<String>? dependencies,
    MilestoneStatus? status,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return Milestone(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      deliverables: deliverables ?? this.deliverables,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      dependencies: dependencies ?? this.dependencies,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  bool get isCompleted => status == MilestoneStatus.completed;
  bool get isInProgress => status == MilestoneStatus.inProgress;
  bool get isBlocked => status == MilestoneStatus.blocked;

  String get estimatedDurationText {
    final days = estimatedDuration.inDays;
    final hours = estimatedDuration.inHours % 24;
    
    if (days > 0) {
      return hours > 0 ? '$days days, $hours hours' : '$days days';
    } else {
      return '$hours hours';
    }
  }

  @override
  String toString() => 'Milestone(title: $title, status: $status)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Milestone &&
        other.id == id &&
        other.title == title &&
        other.description == description;
  }

  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode ^ description.hashCode;
  }
}

