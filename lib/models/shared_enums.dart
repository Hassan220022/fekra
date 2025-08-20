import 'package:json_annotation/json_annotation.dart';

/// Shared Priority enum to avoid conflicts
enum Priority {
  @JsonValue('low')
  low,
  @JsonValue('medium')
  medium,
  @JsonValue('high')
  high,
  @JsonValue('critical')
  critical,
}

/// Effort estimation enum
enum Effort {
  @JsonValue('small')
  small,
  @JsonValue('medium')
  medium,
  @JsonValue('large')
  large,
  @JsonValue('extra_large')
  extraLarge,
}

/// Requirement category enum
enum RequirementCategory {
  @JsonValue('core')
  core,
  @JsonValue('feature')
  feature,
  @JsonValue('integration')
  integration,
  @JsonValue('performance')
  performance,
  @JsonValue('security')
  security,
}

/// Requirement type enum
enum RequirementType {
  @JsonValue('functional')
  functional,
  @JsonValue('non_functional')
  nonFunctional,
  @JsonValue('business')
  business,
  @JsonValue('technical')
  technical,
}

/// Milestone status enum
enum MilestoneStatus {
  @JsonValue('not_started')
  notStarted,
  @JsonValue('in_progress')
  inProgress,
  @JsonValue('completed')
  completed,
  @JsonValue('blocked')
  blocked,
  @JsonValue('cancelled')
  cancelled,
}