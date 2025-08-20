import 'package:json_annotation/json_annotation.dart';
import 'user_story.dart';
import 'functional_requirement.dart';
import 'shared_enums.dart';

part 'prd.g.dart';

@JsonSerializable()
class PRD {
  final String id;
  final String title;
  final String objectives;
  final String problemStatement;
  final String targetAudience;
  final List<String> keyFeatures;
  final List<UserStory> userStories;
  final List<FunctionalRequirement> functionalRequirements;
  final List<String> successMetrics;
  final Map<String, dynamic> technicalConsiderations;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PRD({
    required this.id,
    required this.title,
    required this.objectives,
    required this.problemStatement,
    required this.targetAudience,
    required this.keyFeatures,
    required this.userStories,
    required this.functionalRequirements,
    required this.successMetrics,
    required this.technicalConsiderations,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PRD.fromJson(Map<String, dynamic> json) => _$PRDFromJson(json);

  Map<String, dynamic> toJson() => _$PRDToJson(this);

  PRD copyWith({
    String? id,
    String? title,
    String? objectives,
    String? problemStatement,
    String? targetAudience,
    List<String>? keyFeatures,
    List<UserStory>? userStories,
    List<FunctionalRequirement>? functionalRequirements,
    List<String>? successMetrics,
    Map<String, dynamic>? technicalConsiderations,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PRD(
      id: id ?? this.id,
      title: title ?? this.title,
      objectives: objectives ?? this.objectives,
      problemStatement: problemStatement ?? this.problemStatement,
      targetAudience: targetAudience ?? this.targetAudience,
      keyFeatures: keyFeatures ?? this.keyFeatures,
      userStories: userStories ?? this.userStories,
      functionalRequirements: functionalRequirements ?? this.functionalRequirements,
      successMetrics: successMetrics ?? this.successMetrics,
      technicalConsiderations: technicalConsiderations ?? this.technicalConsiderations,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  int get totalRequirements => functionalRequirements.length;
  int get highPriorityRequirements => 
      functionalRequirements.where((req) => req.priority == Priority.high || req.priority == Priority.critical).length;

  @override
  String toString() => 'PRD(title: $title, features: ${keyFeatures.length})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PRD &&
        other.id == id &&
        other.title == title &&
        other.objectives == objectives;
  }

  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode ^ objectives.hashCode;
  }
}