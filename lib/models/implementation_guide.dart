import 'package:json_annotation/json_annotation.dart';
import 'technical_architecture.dart';
import 'development_roadmap.dart';
import 'milestone.dart';

part 'implementation_guide.g.dart';

@JsonSerializable()
class ImplementationGuide {
  final String id;
  final String title;
  final String overview;
  final TechnicalArchitecture architecture;
  final List<String> recommendedFrameworks;
  final List<String> recommendedLibraries;
  final DevelopmentRoadmap roadmap;
  final List<Milestone> milestones;
  final Map<String, dynamic> bestPractices;
  final List<String> testingStrategy;
  final Map<String, dynamic> deploymentConsiderations;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ImplementationGuide({
    required this.id,
    required this.title,
    required this.overview,
    required this.architecture,
    required this.recommendedFrameworks,
    required this.recommendedLibraries,
    required this.roadmap,
    required this.milestones,
    required this.bestPractices,
    required this.testingStrategy,
    required this.deploymentConsiderations,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ImplementationGuide.fromJson(Map<String, dynamic> json) =>
      _$ImplementationGuideFromJson(json);

  Map<String, dynamic> toJson() => _$ImplementationGuideToJson(this);

  ImplementationGuide copyWith({
    String? id,
    String? title,
    String? overview,
    TechnicalArchitecture? architecture,
    List<String>? recommendedFrameworks,
    List<String>? recommendedLibraries,
    DevelopmentRoadmap? roadmap,
    List<Milestone>? milestones,
    Map<String, dynamic>? bestPractices,
    List<String>? testingStrategy,
    Map<String, dynamic>? deploymentConsiderations,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ImplementationGuide(
      id: id ?? this.id,
      title: title ?? this.title,
      overview: overview ?? this.overview,
      architecture: architecture ?? this.architecture,
      recommendedFrameworks: recommendedFrameworks ?? this.recommendedFrameworks,
      recommendedLibraries: recommendedLibraries ?? this.recommendedLibraries,
      roadmap: roadmap ?? this.roadmap,
      milestones: milestones ?? this.milestones,
      bestPractices: bestPractices ?? this.bestPractices,
      testingStrategy: testingStrategy ?? this.testingStrategy,
      deploymentConsiderations: deploymentConsiderations ?? this.deploymentConsiderations,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  int get totalFrameworks => recommendedFrameworks.length;
  int get totalLibraries => recommendedLibraries.length;
  int get totalMilestones => milestones.length;
  
  double get roadmapProgress => roadmap.progressPercentage;

  @override
  String toString() => 'ImplementationGuide(title: $title, milestones: ${milestones.length})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ImplementationGuide &&
        other.id == id &&
        other.title == title &&
        other.overview == overview;
  }

  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode ^ overview.hashCode;
  }
}