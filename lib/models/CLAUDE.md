# Models Folder

## Purpose
The `models/` folder implements the **Domain Layer** of the Fekra application, containing all business entities and value objects that represent the core concepts of transforming voice ideas into structured product requirements and implementation guides. This folder follows **Domain-Driven Design (DDD)** principles with comprehensive data modeling and JSON serialization support.

## Key Components

### Core Business Entities

#### 1. **idea.dart**
**Role**: Central domain aggregate for the entire application
- **Complete Idea Lifecycle**: From voice recording to finished PRD
- **Status Management**: Draft, transcribing, analyzing, generating, completed, error
- **Rich Metadata**: Creation timestamps, user attribution, categories
- **Content Integration**: Links transcript, PRD, and implementation guide
- **Audio File Management**: File path and processing status

#### 2. **category.dart**
**Role**: Idea organization and classification system
- **Hierarchical Organization**: Support for nested categories
- **Visual Identity**: Icons, colors, and visual styling
- **Usage Analytics**: Idea count and usage statistics
- **User Customization**: Custom categories and system defaults

#### 3. **prd.dart** (Product Requirements Document)
**Role**: AI-generated structured product documentation
- **Executive Summary**: High-level product overview
- **Market Analysis**: Target audience and market positioning
- **Feature Specifications**: Detailed functional requirements
- **Success Metrics**: Measurable goals and KPIs
- **Timeline Planning**: Development milestones and phases

#### 4. **implementation_guide.dart**
**Role**: Technical implementation roadmap and guidance
- **Technical Architecture**: System design and technology stack
- **Development Roadmap**: Step-by-step implementation plan
- **Framework Recommendations**: Technology choices and rationale
- **Project Milestones**: Deliverables and timeline structure

### Supporting Value Objects

#### 5. **user_preferences.dart**
**Role**: User configuration and personalization settings
- **App Preferences**: Theme, language, and UI customization
- **Voice Recording**: Audio quality and recording behavior
- **AI Configuration**: Model selection and generation preferences
- **Privacy Settings**: Data sharing and analytics controls
- **Sync Settings**: Automatic synchronization and frequency

#### 6. **transcription_result.dart**
**Role**: Voice-to-text processing results and metadata
- **Transcribed Text**: Processed speech content
- **Confidence Scores**: Quality metrics for transcription accuracy
- **Processing Metadata**: Duration, file size, and service info
- **Error Handling**: Failure states and retry information

### Detailed Domain Objects

#### 7. **functional_requirement.dart**
**Role**: Individual feature specifications within PRDs
- **Requirement Definition**: Clear feature descriptions
- **Priority Classification**: Must-have, should-have, could-have
- **Acceptance Criteria**: Testable conditions for completion
- **Dependencies**: Relationships with other requirements

#### 8. **user_story.dart**
**Role**: User-centered feature descriptions
- **Persona Definition**: User role and context
- **User Goals**: Desired outcomes and value
- **Acceptance Criteria**: Success conditions
- **Story Points**: Effort estimation and complexity

#### 9. **technical_architecture.dart**
**Role**: System design and technology specifications
- **Technology Stack**: Programming languages and frameworks
- **System Components**: Modules and service architecture
- **Data Architecture**: Database and storage design
- **Integration Points**: APIs and external service connections

#### 10. **development_roadmap.dart**
**Role**: Project timeline and milestone planning
- **Phase Organization**: Development stages and priorities
- **Milestone Definition**: Key deliverables and deadlines
- **Resource Planning**: Team and skill requirements
- **Risk Assessment**: Potential challenges and mitigation

#### 11. **milestone.dart**
**Role**: Individual project milestones and deliverables
- **Deliverable Definition**: Specific outcomes and artifacts
- **Timeline Management**: Due dates and dependencies
- **Success Criteria**: Completion requirements
- **Status Tracking**: Progress monitoring and updates

### Shared Infrastructure

#### 12. **shared_enums.dart**
**Role**: Application-wide enumeration definitions
- **Idea Status**: Lifecycle state management
- **Priority Levels**: Importance classification
- **Category Types**: Organization taxonomy
- **Processing States**: System operation status

## Architecture Pattern

### Domain-Driven Design Implementation
```dart
// Rich domain objects with business logic
class Idea {
  // Immutable value object
  final String id;
  final String title;
  final IdeaStatus status;
  
  // Business logic methods
  bool get isCompleted => status == IdeaStatus.completed;
  bool get hasPRD => prd != null;
  bool get hasImplementationGuide => implementationGuide != null;
  
  // Domain operations
  Idea markAsCompleted() => copyWith(status: IdeaStatus.completed);
}
```

### JSON Serialization Pattern
```dart
// Automatic JSON serialization with json_annotation
@JsonSerializable()
class Category {
  const Category({/* ... */});
  
  factory Category.fromJson(Map<String, dynamic> json) => 
      _$CategoryFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryToJson(this);
}
```

## Dependencies
- **Upstream**: json_annotation (serialization), Flutter foundation
- **Downstream**: Used by providers, repositories, services, and UI components
- **Generated Files**: Corresponding .g.dart files for JSON serialization

## Duplication Check
✅ **No Significant Duplication Found**
- Each model serves a distinct domain purpose
- Shared concepts properly extracted to enums and base classes
- JSON serialization follows consistent patterns
- Common properties appropriately abstracted

⚠️ **Minor Overlap Considerations**:
- Some timestamp patterns could be unified with a base entity class
- Validation logic could be centralized for similar field types

## Usage Examples

### Creating Domain Objects
```dart
// Rich domain object creation
final idea = Idea(
  id: uuid.v4(),
  title: 'Smart Home App',
  transcript: transcriptionResult.text,
  status: IdeaStatus.draft,
  categoryIds: [categoryId],
  createdAt: DateTime.now(),
  userId: currentUser.id,
);
```

### Status Management
```dart
// Business logic in domain objects
if (idea.isReadyForGeneration) {
  final updatedIdea = idea.copyWith(
    status: IdeaStatus.generating,
    updatedAt: DateTime.now(),
  );
}
```

### JSON Serialization
```dart
// Seamless persistence integration
final json = idea.toJson();
final savedIdea = await repository.save(json);
final restoredIdea = Idea.fromJson(savedIdea);
```

## Best Practices
1. **Immutable Objects**: All models are immutable value objects
2. **Rich Domain Logic**: Include business rules and validation in models
3. **Consistent Serialization**: Use json_annotation for all models
4. **Semantic Naming**: Clear, domain-appropriate property names
5. **Type Safety**: Leverage Dart's type system and null safety
6. **Documentation**: Document complex business rules and relationships

## Integration Points
- **Providers**: State management and UI binding
- **Repositories**: Data persistence and retrieval
- **Services**: Business logic execution and external integrations
- **Widgets**: UI rendering and user interaction

## Future Considerations
- **Validation Framework**: Centralized validation logic
- **Event Sourcing**: Domain event tracking for complex workflows
- **Base Entity Classes**: Common patterns like timestamps and IDs
- **Value Object Library**: Reusable value objects across domains