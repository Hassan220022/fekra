import 'package:json_annotation/json_annotation.dart';
import 'shared_enums.dart';

part 'functional_requirement.g.dart';

@JsonSerializable()
class FunctionalRequirement {
  final String id;
  final String title;
  final String description;
  final List<String> acceptanceCriteria;
  final RequirementType type;
  final Priority priority;
  final List<String> dependencies;

  const FunctionalRequirement({
    required this.id,
    required this.title,
    required this.description,
    required this.acceptanceCriteria,
    required this.type,
    required this.priority,
    this.dependencies = const [],
  });

  factory FunctionalRequirement.fromJson(Map<String, dynamic> json) =>
      _$FunctionalRequirementFromJson(json);

  Map<String, dynamic> toJson() => _$FunctionalRequirementToJson(this);

  @override
  String toString() => '$title: $description';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FunctionalRequirement &&
        other.id == id &&
        other.title == title &&
        other.description == description;
  }

  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode ^ description.hashCode;
  }
}

