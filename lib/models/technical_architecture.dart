import 'package:json_annotation/json_annotation.dart';

part 'technical_architecture.g.dart';

@JsonSerializable()
class TechnicalArchitecture {
  final String id;
  final String overview;
  final List<String> components;
  final Map<String, String> technologies;
  final List<String> patterns;
  final Map<String, dynamic> infrastructure;
  final List<String> securityConsiderations;
  final List<String> scalabilityConsiderations;

  const TechnicalArchitecture({
    required this.id,
    required this.overview,
    required this.components,
    required this.technologies,
    required this.patterns,
    required this.infrastructure,
    required this.securityConsiderations,
    required this.scalabilityConsiderations,
  });

  factory TechnicalArchitecture.fromJson(Map<String, dynamic> json) =>
      _$TechnicalArchitectureFromJson(json);

  Map<String, dynamic> toJson() => _$TechnicalArchitectureToJson(this);

  TechnicalArchitecture copyWith({
    String? id,
    String? overview,
    List<String>? components,
    Map<String, String>? technologies,
    List<String>? patterns,
    Map<String, dynamic>? infrastructure,
    List<String>? securityConsiderations,
    List<String>? scalabilityConsiderations,
  }) {
    return TechnicalArchitecture(
      id: id ?? this.id,
      overview: overview ?? this.overview,
      components: components ?? this.components,
      technologies: technologies ?? this.technologies,
      patterns: patterns ?? this.patterns,
      infrastructure: infrastructure ?? this.infrastructure,
      securityConsiderations: securityConsiderations ?? this.securityConsiderations,
      scalabilityConsiderations: scalabilityConsiderations ?? this.scalabilityConsiderations,
    );
  }

  @override
  String toString() => 'TechnicalArchitecture(components: ${components.length})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TechnicalArchitecture &&
        other.id == id &&
        other.overview == overview;
  }

  @override
  int get hashCode {
    return id.hashCode ^ overview.hashCode;
  }
}