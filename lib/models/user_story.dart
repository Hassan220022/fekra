import 'package:json_annotation/json_annotation.dart';
import 'shared_enums.dart';

part 'user_story.g.dart';

@JsonSerializable()
class UserStory {
  final String id;
  final String role;
  final String feature;
  final String benefit;
  final List<String> acceptanceCriteria;
  final Priority priority;

  const UserStory({
    required this.id,
    required this.role,
    required this.feature,
    required this.benefit,
    required this.acceptanceCriteria,
    required this.priority,
  });

  factory UserStory.fromJson(Map<String, dynamic> json) =>
      _$UserStoryFromJson(json);

  Map<String, dynamic> toJson() => _$UserStoryToJson(this);

  String get formattedStory =>
      'As a $role, I want $feature, so that $benefit';

  @override
  String toString() => formattedStory;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserStory &&
        other.id == id &&
        other.role == role &&
        other.feature == feature &&
        other.benefit == benefit;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        role.hashCode ^
        feature.hashCode ^
        benefit.hashCode;
  }
}

