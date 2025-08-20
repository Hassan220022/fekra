# Design Document

## Overview

The Voice Idea Capture app is a Flutter mobile application that transforms spoken ideas into structured Product Requirements Documents (PRDs) and implementation guides. The app features a clean, modern interface inspired by expense tracking applications, with a prominent voice recording capability as the primary interaction method.

The application follows a streamlined workflow: users record their ideas through voice input, the audio is transcribed to text, AI analyzes the transcript to generate comprehensive PRDs and implementation guides, and users can organize and manage their captured ideas through an intuitive interface.

## Architecture

### High-Level Architecture

The application follows a layered architecture pattern with clear separation of concerns:

```

┌─────────────────────────────────────────┐
│              Presentation Layer         │
│  (UI Widgets, State Management)         │
├─────────────────────────────────────────┤
│              Business Logic Layer       │
│  (Services, Use Cases, Models)          │
├─────────────────────────────────────────┤
│              Data Layer                 │
│  (Repositories, Data Sources)           │
├─────────────────────────────────────────┤
│              External Services          │
│  (Convex, Speech-to-Text, AI APIs)      │
└─────────────────────────────────────────┘

````

### Technology Stack

- **Frontend**: Flutter (Dart), Material 3, minimal dependencies
- **Backend**: **Convex** (document database, server functions, file storage, scheduling)
- **Authentication**: OIDC-based (e.g., Auth0, Clerk) integrated with Convex Auth
- **Speech-to-Text**: OpenAI Whisper API (or pluggable STT provider)
- **AI Processing**: OpenAI GPT or compatible LLM for PRD generation
- **State Management**: Provider or Riverpod
- **Local Storage**: SharedPreferences (for lightweight cache/flags) + on-disk audio cache
- **Sync**: App → Convex HTTP Actions / Convex functions (with auth token), retry queue

> Note: Flutter talks to Convex via authenticated HTTP (Convex HTTP actions / endpoints). We verify the user token server-side and enforce access control inside Convex functions.

## Components and Interfaces

### Core Components

#### 1. Authentication Module
- **AuthService**: Manages user authentication flows (Apple/Google via OIDC provider SDK)
- **AuthRepository**: Persists tokens/claims locally (secure storage) and provides them to API calls
- **OIDC Providers**: Apple and Google sign-in via Auth0/Clerk (Flutter SDK); pass ID token to Convex

```dart
abstract class AuthService {
  Future<AuthResult> signInWithApple();
  Future<AuthResult> signInWithGoogle();
  Future<void> signOut();
  Stream<AuthState> get authStateChanges;
}

class AuthResult {
  final String userId;
  final String idToken; // OIDC/JWT to send in Authorization header to Convex
  AuthResult(this.userId, this.idToken);
}
````

#### 2. Voice Recording Module

* **VoiceRecorderService**: Handles audio recording functionality
* **AudioProcessor**: Manages audio file processing and validation
* **PermissionManager**: Handles microphone permissions

```dart
abstract class VoiceRecorderService {
  Future<bool> requestPermissions();
  Future<void> startRecording();
  Future<String> stopRecording(); // Returns file path
  Stream<RecordingState> get recordingStateStream;
}
```

#### 3. Speech-to-Text Module

* **TranscriptionService** (Whisper or pluggable): Converts audio to text
* **TranscriptionRepository**: Manages transcription data and retries
* **AudioFileProcessor**: Prepares audio files (format conversion, compression)

```dart
abstract class TranscriptionService {
  Future<TranscriptionResult> transcribeAudio(String audioFilePath, {String? language});
  Future<TranscriptionResult> retryTranscription(String audioFilePath);
  Future<String> prepareForStt(String audioFilePath); // Convert to supported format
}
```

#### 4. AI Processing Module

* **IdeaAnalysisService**: Analyzes transcripts and generates PRDs
* **PRDGenerator**: Creates structured PRD documents
* **ImplementationGuideGenerator**: Creates technical implementation guides

```dart
abstract class IdeaAnalysisService {
  Future<IdeaAnalysis> analyzeIdea(String transcript);
  Future<PRD> generatePRD(IdeaAnalysis analysis);
  Future<ImplementationGuide> generateImplementationGuide(PRD prd);
  Future<void> regenerateFromTranscript(String ideaId, String updatedTranscript);
}
```

#### 5. Data Management Module

* **IdeaRepository**: Manages idea CRUD via Convex endpoints
* **CategoryRepository**: Handles idea categorization
* **SyncService**: Manages background retries and batching

```dart
abstract class IdeaRepository {
  Future<List<Idea>> getAllIdeas();
  Future<Idea> getIdeaById(String id);
  Future<void> saveIdea(Idea idea);
  Future<void> updateIdea(Idea idea);
  Future<void> deleteIdea(String id);
  Stream<List<Idea>> watchIdeas(); // Implement via polling or push if available
}
```

### UI Components

#### 1. Main Ideas Screen

* **IdeasListWidget**: Displays all captured ideas
* **FloatingRecordButton**: Primary voice recording trigger
* **CategoryFilterWidget**: Filters ideas by category
* **SearchWidget**: Text-based idea search

#### 2. Recording Screen

* **RecordingIndicator**: Visual feedback during recording
* **WaveformVisualizer**: Audio level visualization
* **RecordingControls**: Start/stop/cancel controls
* **TranscriptionDisplay**: Shows transcribed text

#### 3. Idea Detail Screen

* **TranscriptEditor**: Editable transcript view
* **PRDViewer**: Formatted PRD display
* **ImplementationGuideViewer**: Technical guide display
* **RegenerateButton**: Triggers content regeneration

#### 4. Authentication Screens

* **WelcomeScreen**: Initial app introduction
* **SignInScreen**: OAuth provider selection
* **ProfileScreen**: User account management

## Data Models

### Core Data Models (Flutter)

```dart
class Idea {
  final String id;
  final String title;
  final String transcript;
  final String summary;
  final PRD prd;
  final ImplementationGuide implementationGuide;
  final List<String> categories;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String userId;

  Idea({
    required this.id,
    required this.title,
    required this.transcript,
    required this.summary,
    required this.prd,
    required this.implementationGuide,
    required this.categories,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
  });
}

class PRD {
  final String title;
  final String objectives;
  final List<String> keyFeatures;
  final List<UserStory> userStories;
  final List<FunctionalRequirement> functionalRequirements;
  // ... toJson/fromJson omitted for brevity
}

class ImplementationGuide {
  final TechnicalArchitecture architecture;
  final List<String> recommendedFrameworks;
  final DevelopmentRoadmap roadmap;
  final List<Milestone> milestones;
}

class TranscriptionResult {
  final String text;
  final double confidence;
  final Duration duration;
  final bool isSuccess;
  final String? errorMessage;

  TranscriptionResult({
    required this.text,
    required this.confidence,
    required this.duration,
    required this.isSuccess,
    this.errorMessage,
  });
}
```

## Convex Data Model & Server

### Convex Schema (TypeScript)

```ts
// convex/schema.ts
import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";

export default defineSchema({
  ideas: defineTable({
    userId: v.string(),
    title: v.string(),
    transcript: v.string(),
    summary: v.optional(v.string()),
    prd: v.optional(v.any()),
    implementationGuide: v.optional(v.any()),
    categories: v.array(v.string()),
    createdAt: v.number(), // Date.now()
    updatedAt: v.number(),
  })
    .index("by_user", ["userId"])
    .index("by_user_updated", ["userId", "updatedAt"]),

  categories: defineTable({
    userId: v.string(),
    name: v.string(),
    color: v.optional(v.string()),
    createdAt: v.number(),
  }).index("by_user_name", ["userId", "name"]),

  audioFiles: defineTable({
    ideaId: v.id("ideas"),
    userId: v.string(),
    storageId: v.id("_storage"), // Convex file storage
    durationSec: v.optional(v.number()),
    sizeBytes: v.optional(v.number()),
    createdAt: v.number(),
  }).index("by_idea", ["ideaId"]),
});
```

### Access Control (Function-Level Authorization)

Convex enforces access in queries/mutations/actions. Use OIDC provider (e.g., Auth0). Flutter obtains an ID token and sends it as `Authorization: Bearer <token>`. On the server:

```ts
// convex/utils/auth.ts
import { QueryCtx, MutationCtx, ActionCtx } from "convex/server";

export function requireUser(ctx: QueryCtx | MutationCtx | ActionCtx) {
  const identity = ctx.auth.getUserIdentity();
  if (!identity) throw new Error("Unauthorized");
  return identity; // contains subject, issuer, etc.
}
```

### Queries/Mutations

```ts
// convex/ideas.ts
import { query, mutation, action } from "convex/server";
import { v } from "convex/values";
import { requireUser } from "./utils/auth";

export const list = query({
  args: { q: v.optional(v.string()), categories: v.optional(v.array(v.string())) },
  handler: async (ctx, args) => {
    const user = requireUser(ctx);
    let cursor = ctx.db.query("ideas").withIndex("by_user", (q) => q.eq("userId", user.subject));
    const ideas = await cursor.collect();
    return ideas.filter((i) => {
      const okQ = !args.q || (i.title + " " + i.transcript).toLowerCase().includes(args.q!.toLowerCase());
      const okC = !args.categories || args.categories.every((c) => i.categories.includes(c));
      return okQ && okC;
    });
  },
});

export const create = mutation({
  args: {
    title: v.string(),
    transcript: v.string(),
    summary: v.optional(v.string()),
    prd: v.optional(v.any()),
    implementationGuide: v.optional(v.any()),
    categories: v.optional(v.array(v.string())),
  },
  handler: async (ctx, args) => {
    const user = requireUser(ctx);
    const now = Date.now();
    return await ctx.db.insert("ideas", {
      userId: user.subject,
      title: args.title,
      transcript: args.transcript,
      summary: args.summary,
      prd: args.prd,
      implementationGuide: args.implementationGuide,
      categories: args.categories ?? [],
      createdAt: now,
      updatedAt: now,
    });
  },
});

export const update = mutation({
  args: { id: v.id("ideas"), patch: v.any() },
  handler: async (ctx, { id, patch }) => {
    const user = requireUser(ctx);
    const idea = await ctx.db.get(id);
    if (!idea || idea.userId !== user.subject) throw new Error("Not found");
    return await ctx.db.patch(id, { ...patch, updatedAt: Date.now() });
  },
});

export const remove = mutation({
  args: { id: v.id("ideas") },
  handler: async (ctx, { id }) => {
    const user = requireUser(ctx);
    const idea = await ctx.db.get(id);
    if (!idea || idea.userId !== user.subject) throw new Error("Not found");
    await ctx.db.delete(id);
  },
});
```

### File Storage (Audio Upload via HTTP Action)

```ts
// convex/upload.ts
import { httpAction } from "convex/server";
import { requireUser } from "./utils/auth";

export const POST = httpAction(async (ctx, req) => {
  const user = requireUser(ctx);
  const contentType = req.headers.get("content-type") || "";
  if (!contentType.startsWith("audio/") && !contentType.includes("octet-stream")) {
    return new Response("Invalid content type", { status: 400 });
  }
  const bytes = new Uint8Array(await req.arrayBuffer());
  const storageId = await ctx.storage.store(bytes);
  return new Response(JSON.stringify({ storageId }), { status: 200 });
});
```

> Client: send `Authorization: Bearer <idToken>` header and the audio bytes to `/upload`.

## Error Handling

### Error Categories

1. **Authentication Errors**

   * OAuth provider failures
   * Session expiration
   * Network connectivity issues

2. **Recording Errors**

   * Microphone permission denied
   * Audio recording failures
   * Storage space insufficient

3. **Transcription Errors**

   * Whisper API failures
   * Audio format compatibility issues
   * API rate limiting or quota exceeded
   * Poor audio quality affecting transcription accuracy

4. **AI Processing Errors**

   * API rate limiting
   * Content analysis failures
   * Generation timeout

5. **Data Synchronization Errors**

   * Network connectivity issues
   * **Convex** service unavailability
   * Conflict resolution failures (client-side edits vs. server state)

### Error Handling Strategy

```dart
class AppError {
  final ErrorType type;
  final String message;
  final String? details;
  final bool isRetryable;
  final DateTime timestamp;
}

enum ErrorType {
  authentication,
  recording,
  transcription,
  aiProcessing,
  network,
  storage,
  unknown
}

class ErrorHandler {
  static void handleError(AppError error) {
    // Log error
    // Show user-friendly message
    // Trigger retry mechanism if applicable
    // Report to crash analytics
  }
}
```

### User Experience for Errors

* **Graceful Degradation**: App continues to function with reduced capabilities
* **Retry Mechanisms**: Automatic retry for transient failures (exponential backoff)
* **Offline Support**: Local storage with sync when connectivity returns
* **User Feedback**: Clear, actionable error messages
* **Progress Indicators**: Show processing status and potential wait times

## Testing Strategy

### Unit Testing

* Service layer logic
* Data model validation
* Utility functions
* Error handling scenarios

### Integration Testing

* Convex HTTP action/function integration (auth + CRUD)
* Authentication flows (OIDC provider tokens)
* Whisper API integration
* GPT API integration for PRD generation

### Widget Testing

* UI component behavior
* User interaction flows
* State management
* Navigation logic

### End-to-End Testing

* Complete user journeys
* Cross-platform compatibility
* Performance under load
* Offline/online transitions

### Test Structure

```dart
group('IdeaAnalysisService', () {
  late IdeaAnalysisService service;
  late MockAIProvider mockAIProvider;

  setUp(() {
    mockAIProvider = MockAIProvider();
    service = IdeaAnalysisService(mockAIProvider);
  });

  test('should generate PRD from transcript', () async {
    // Test implementation
  });

  test('should handle AI service failures gracefully', () async {
    // Test implementation
  });
});
```

## Performance Considerations

### Audio Processing

* Convert audio to STT-compatible formats (MP3, MP4, MPEG, MPGA, M4A, WAV, WEBM)
* Compress audio files for efficient transmission (e.g., below provider limits)
* Implement audio quality validation and enhancement
* Handle audio file chunking for longer recordings if needed

### AI Processing

* Implement request queuing for API rate limiting
* Cache generated content to avoid regeneration
* Use streaming responses when available for large content

### Data Synchronization

* Batch writes where possible (create idea + upload audio metadata)
* Use **Convex** scheduling for maintenance tasks if needed
* Polling or manual refresh for list updates (or add push later)

### UI Performance

* Lazy loading for large idea lists
* Efficient state management to minimize rebuilds
* Debounced search and category filters

## Security Considerations

### Authentication Security

* Use OIDC provider (Auth0/Clerk) with Apple/Google OAuth
* Secure token storage on device (e.g., flutter\_secure\_storage)
* Pass ID token via `Authorization: Bearer <token>` to Convex
* Server validates identity with `ctx.auth.getUserIdentity()`

### Data Protection

* Store audio in **Convex file storage**; restrict access via server functions
* Use HTTPS for all network communications
* Enforce per-user access checks inside Convex functions

### Privacy Considerations

* Request minimal permissions
* Provide clear privacy policy
* Allow users to delete their data (ideas, audio)
* Implement data export functionality (JSON + PDF summary)

### API Security

* Keep provider API keys server-side (Convex actions/functions)
* Implement client-side backoff for provider rate limits
* Validate all inputs on the server
* Size/type validation for audio uploads

## Deployment and Infrastructure

### Mobile App Distribution

* iOS: App Store distribution
* Android: Google Play Store distribution
* Code signing and certificate management

### Backend Infrastructure

* **Convex** hosted backend (functions, database, storage)
* Backups and environment separation (dev/staging/prod)
* Observability: Convex logs + client analytics
* Performance optimization (indexes, compact documents)

### CI/CD Pipeline

* Automated tests on pull requests
* Automated Flutter builds for different environments
* Automated deployment of Convex schema/functions
* Version management and rollback capabilities

---

This design replaces Supabase with **Convex** for database, file storage, authentication verification, and server-side logic, while preserving the original product goals, architecture, and UX. It uses function-level access control (`ctx.auth.getUserIdentity()`) and Convex storage for audio, with Flutter communicating via authenticated HTTP actions and Convex functions.
