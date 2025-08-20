# Services Layer Documentation

## Purpose
The services folder contains the business logic layer of the Fekra app. This layer orchestrates complex operations, manages application state, handles external integrations, and provides high-level APIs for the UI layer. Services encapsulate business rules, coordinate between different data sources, and manage the application's core workflows.

## Key Components

### 1. **auth_service.dart**
- **Role**: Handles all authentication operations and user management
- **Key Features**:
  - Multi-provider OAuth (Apple, Google)
  - Email/password authentication
  - Secure nonce generation for OAuth flows
  - User profile creation and management
  - Session management and refresh
  - Password reset functionality
- **External Integration**: Apple Sign-In, Google Sign-In, Supabase Auth
- **Security**: PKCE flow, nonce validation, secure token handling

### 2. **openai_service.dart**
- **Role**: Manages all AI operations through OpenAI APIs
- **Key Features**:
  - Whisper audio transcription with file validation
  - GPT chat completions for content generation
  - API key validation and health checks
  - Rate limiting and error handling
  - Model management and selection
  - Configurable temperature and token limits
- **External Integration**: OpenAI Whisper API, GPT API
- **Error Handling**: Comprehensive error categorization and retry logic

### 3. **idea_analysis_service.dart**
- **Role**: Orchestrates AI-powered idea analysis and content generation
- **Key Features**:
  - PRD (Product Requirements Document) generation
  - Implementation guide creation
  - Title and summary extraction
  - Structured JSON parsing from AI responses
  - Complex prompt engineering
  - User story and requirement parsing
- **Dependencies**: OpenAI Service
- **Output**: Structured models (PRD, ImplementationGuide, UserStory, etc.)

### 4. **idea_processing_service.dart**
- **Role**: Orchestrates the complete idea workflow from audio to documentation
- **Key Features**:
  - End-to-end idea processing pipeline
  - Status tracking and progress callbacks
  - Error recovery and state management
  - Modular processing (basic vs complete)
  - Content regeneration capabilities
- **Status**: Partially implemented (contains TODO placeholders)
- **Workflow**: Audio → Transcription → Analysis → PRD → Implementation Guide

### 5. **voice_recorder_service.dart**
- **Role**: Manages audio recording operations and state
- **Key Features**:
  - Multi-state recording management (idle, recording, paused, stopped, error)
  - Real-time duration tracking with streams
  - File validation (size, duration limits)
  - Permission management integration
  - Automatic recording limits and cleanup
  - Recording session metadata capture
- **External Integration**: Device microphone, storage system
- **Real-time**: Stream-based state and duration updates

### 6. **supabase_service.dart**
- **Role**: Core database and backend service management
- **Key Features**:
  - Singleton Supabase client management
  - Initialization and configuration
  - Authentication state management
  - User profile operations
  - Connection validation and health checks
  - Debug logging and monitoring
- **Initialization**: App-wide service initialization
- **Configuration**: Environment-based setup with validation

### 7. **permission_service.dart**
- **Role**: Handles device permissions and system access
- **Key Features**:
  - Microphone permission management
  - Storage permission handling
  - Permission status checking
  - User-friendly permission flows
- **Platform**: Cross-platform permission handling

### 8. **session_service.dart**
- **Role**: Manages user sessions and application state persistence
- **Key Features**:
  - Session lifecycle management
  - State persistence across app launches
  - User preference management
  - Session validation and refresh

### 9. **navigation_service.dart**
- **Role**: Provides centralized navigation management
- **Key Features**:
  - Global navigation context
  - Route management
  - Deep linking support
  - Navigation state tracking

### 10. **app_lifecycle_service.dart**
- **Role**: Manages application lifecycle events
- **Key Features**:
  - App state change handling
  - Background/foreground transitions
  - Resource management during lifecycle changes
  - Cleanup operations

### 11. **content_regeneration_service.dart**
- **Role**: Handles content regeneration and updates
- **Key Features**:
  - AI content refresh capabilities
  - Version management for generated content
  - User-initiated regeneration workflows

### 12. **whisper_transcription_service.dart**
- **Role**: Dedicated service for audio transcription operations
- **Key Features**:
  - Audio file processing
  - Transcription result management
  - Quality validation and enhancement

## Architecture Pattern

### Service Layer Architecture
- **Singleton Pattern**: Most services use singleton instances for global access
- **Dependency Injection**: Services depend on other services through constructor injection
- **Stream-Based Communication**: Real-time updates through Dart streams
- **Error Boundary**: Comprehensive error handling with custom error types
- **State Management**: Services maintain internal state and expose it through streams

### Business Logic Organization
- **Domain-Specific Services**: Each service handles a specific business domain
- **Orchestration Services**: Higher-level services coordinate multiple operations
- **Integration Services**: Services that wrap external APIs and SDKs
- **Infrastructure Services**: Core system services (auth, database, navigation)

## Dependencies

### Internal Dependencies
- `../models/`: All data models and enums
- `../utils/`: Logging, error handling, configuration utilities
- `../constants/`: Application constants and configuration
- `../repositories/`: Data access layer (used by some services)

### External Dependencies
- `supabase_flutter`: Backend and authentication
- `dio`: HTTP client for API calls
- `record`: Audio recording functionality
- `sign_in_with_apple`: Apple authentication
- `google_sign_in`: Google authentication
- `crypto`: Cryptographic operations
- `uuid`: Unique identifier generation

## Integration Points

### With Repository Layer
- **Data Orchestration**: Services coordinate multiple repository operations
- **Transaction Management**: Services handle complex data operations
- **Business Rules**: Services enforce business logic before data operations

### With UI Layer
- **State Exposure**: Services provide streams for reactive UI updates
- **Command Interface**: Services expose methods for UI-triggered operations
- **Error Handling**: Services provide user-friendly error messages

### With External APIs
- **OpenAI Integration**: AI-powered content generation and transcription
- **Supabase Integration**: Real-time database and authentication
- **OAuth Providers**: Third-party authentication services
- **Device APIs**: Microphone, storage, and system permissions

## Duplication Check

### ✅ Minimal Duplication Found
Most services have distinct responsibilities with appropriate separation of concerns.

### Potential Overlap Areas
1. **Audio Processing**: 
   - `voice_recorder_service.dart` (recording)
   - `whisper_transcription_service.dart` (transcription)
   - `openai_service.dart` (AI transcription)
   - **Status**: Appropriate separation - different aspects of audio workflow

2. **AI Content Generation**:
   - `idea_analysis_service.dart` (content analysis)
   - `content_regeneration_service.dart` (content updates)
   - **Status**: Complementary services with different responsibilities

3. **State Management**:
   - Multiple services maintain internal state
   - **Status**: Appropriate - each service manages its domain state

### Shared Patterns (By Design)
- **Error Handling**: Consistent AppError usage across services
- **Logging**: Standardized AppLogger integration
- **Singleton Pattern**: Common pattern for global service access
- **Stream Communication**: Consistent reactive programming patterns

## Service Orchestration Flow

```
User Interaction (UI)
    ↓
Provider/State Management
    ↓
Service Layer (Business Logic) ← YOU ARE HERE
    ├── Authentication Flow: AuthService → SupabaseService
    ├── Idea Processing: IdeaProcessingService → VoiceRecorderService → OpenAIService → IdeaAnalysisService
    ├── Content Generation: IdeaAnalysisService → OpenAIService
    └── Data Operations: Service Layer → Repository Layer → SupabaseService
    ↓
External APIs (OpenAI, Supabase, OAuth Providers)
```

## Implementation Status

### ✅ Fully Implemented
- `auth_service.dart` - Complete authentication flows
- `openai_service.dart` - Full AI integration
- `idea_analysis_service.dart` - Complete AI content generation
- `voice_recorder_service.dart` - Full recording functionality
- `supabase_service.dart` - Complete backend integration

### 🚧 Partially Implemented
- `idea_processing_service.dart` - Contains TODO placeholders for full workflow
- `content_regeneration_service.dart` - Basic structure, needs implementation
- `whisper_transcription_service.dart` - May need integration with OpenAI service

### 📋 Framework Ready
- `app_lifecycle_service.dart` - Framework established
- `navigation_service.dart` - Core structure present
- `session_service.dart` - Basic session management
- `permission_service.dart` - Permission handling framework

## Best Practices Implemented

1. **Single Responsibility**: Each service has a clear, focused responsibility
2. **Dependency Injection**: Clean service dependencies through constructor injection
3. **Error Handling**: Comprehensive error handling with custom error types
4. **Logging**: Detailed logging for debugging and monitoring
5. **Stream-Based**: Reactive programming with Dart streams
6. **Configuration Management**: Environment-based configuration
7. **Resource Management**: Proper disposal and cleanup patterns
8. **Type Safety**: Strong typing throughout the service layer

## Future Considerations

1. **Service Health Monitoring**: Add health check endpoints for all external services
2. **Retry Logic**: Implement exponential backoff for network operations
3. **Caching Strategy**: Add intelligent caching for AI responses and data
4. **Analytics Integration**: Add user behavior and performance analytics
5. **Offline Support**: Implement offline-first capabilities with sync
6. **Testing Strategy**: Comprehensive unit and integration testing
7. **Performance Optimization**: Add performance monitoring and optimization
8. **Security Hardening**: Enhanced security measures for sensitive operations