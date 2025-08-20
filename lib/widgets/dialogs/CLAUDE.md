# Dialogs Widgets

## Purpose
The dialogs widgets module provides specialized modal dialog components for complex user interactions, particularly focused on content regeneration workflows with progress tracking, error handling, and user feedback mechanisms.

## Component Architecture

### Core Components
- **RegenerationDialog**: Advanced modal dialog for AI content regeneration with real-time progress tracking, error handling, and animated feedback

### Dialog Structure
```
RegenerationDialog
├── Dialog Container (custom styling with shadows)
├── Header Section
│   ├── Animated Icon (pulse animation)
│   ├── Status Title (dynamic based on state)
│   └── Status Description (contextual messaging)
├── Progress Section
│   ├── Animated Progress Bar (gradient fill)
│   ├── Progress Percentage
│   └── Current Status Message
└── Actions Section
    ├── Error State Actions (Cancel, Retry)
    ├── Completed State Actions (Done)
    └── In-Progress Actions (Cancel)
```

## Reusability

### High Reusability Features
- **Configurable Content Types**: Support for PRD regeneration, implementation guide regeneration, or both
- **Generic Progress System**: Adaptable progress tracking for any multi-step process
- **Error Recovery**: Built-in retry mechanisms with user-friendly error handling
- **Animation System**: Reusable animation controllers for various dialog states

### Configuration Options
- **Content Selection**: Choose what to regenerate (PRD, guide, or both)
- **Source Data**: Original idea and updated transcript for context
- **Callback Handling**: Completion, cancellation, and error callbacks
- **Progress Customization**: Custom status messages and progress indicators

## Dependencies

### External Dependencies
- `TickerProviderStateMixin` for animation lifecycle management
- Flutter animation system (AnimationController, Tween, CurvedAnimation)

### Internal Dependencies
- `ContentRegenerationService` for AI processing backend
- `Idea` model for data structure and state management
- `RegenerationResult` and `RegenerationProgress` for process tracking
- `AppColors` for consistent theming and gradient styling

## UI Patterns

### Visual Design
- **Modern Dialog Design**: Rounded corners, custom shadows, and elevated appearance
- **Gradient Animations**: Smooth gradient fills for progress bars and backgrounds
- **State-Based Icons**: Dynamic icon changes (processing, success, error) with pulse animations
- **Progressive Disclosure**: Different UI elements shown based on current state

### Interaction Patterns
- **Modal Workflow**: Full-screen modal focus during regeneration process
- **Progress Feedback**: Real-time progress updates with percentage and status text
- **Error Recovery**: Clear error messaging with retry and cancel options
- **Completion Confirmation**: Success state with clear completion actions

## State Management

### Dialog State Management
- **Progress State**: Tracks current regeneration step and overall progress
- **Animation State**: Multiple animation controllers for different visual elements
- **Error State**: Handles error conditions with recovery options
- **Completion State**: Manages successful completion and result handling

### Animation System
```dart
Animation Controllers:
├── _progressController (progress bar filling)
├── _pulseController (icon pulsing effect)
├── _progressAnimation (smooth progress transitions)
└── _pulseAnimation (breathing effect for icons)
```

### Process Flow State
```dart
RegenerationProgress Enum:
├── analyzing (10% - analyzing transcript)
├── generatingPRD (40% - creating PRD)
├── generatingGuide (70% - creating implementation guide)
├── completing (90% - finalizing content)
└── completed (100% - process finished)
```

## Composition

### Dialog Lifecycle
```dart
RegenerationDialog Workflow:
1. Initialize → Setup animations and start regeneration
2. Progress Updates → Update UI based on service progress
3. Error Handling → Show error state with retry options
4. Completion → Display success and return results
5. Cleanup → Dispose animations and close dialog
```

### Component Structure
```dart
RegenerationDialog
├── initState()
│   ├── Setup Animation Controllers
│   ├── Configure Progress Animations
│   └── Start Regeneration Process
├── _startRegeneration()
│   ├── Progress Simulation (UX feedback)
│   ├── Service Integration (actual AI processing)
│   └── Result Handling (success/error)
├── _updateProgress()
│   ├── State Updates
│   ├── Animation Triggers
│   └── UI Refresh
└── Build Methods
    ├── _buildHeader() (icon, title, description)
    ├── _buildProgressSection() (bar, percentage, status)
    └── _buildActions() (state-based action buttons)
```

### Error Handling Integration
```dart
Error Recovery Flow:
1. Service Error → Set error state
2. Display Error UI → Show error message and actions
3. User Action → Retry or cancel
4. Retry Logic → Reset state and restart process
5. Cancel Logic → Close dialog and notify parent
```

### Progress Animation Coordination
```dart
Progress Animation System:
├── Linear Progress Bar (animated percentage filling)
├── Icon Pulse Animation (breathing effect during processing)
├── Gradient Background (smooth color transitions)
└── State Transitions (smooth switching between states)
```

### Usage Patterns

#### Basic Regeneration
```dart
showDialog(
  context: context,
  barrierDismissible: false,
  builder: (context) => RegenerationDialog(
    originalIdea: currentIdea,
    updatedTranscript: editedTranscript,
    regeneratePRD: true,
    regenerateGuide: true,
    onComplete: (result) => handleRegenerationComplete(result),
    onCancel: () => handleRegenerationCancel(),
  ),
)
```

#### Selective Regeneration
```dart
// Regenerate only PRD
RegenerationDialog(
  originalIdea: idea,
  updatedTranscript: newTranscript,
  regeneratePRD: true,
  regenerateGuide: false,
  // ... callbacks
)
```

### Cross-Component Communication
- **Service Integration**: Direct communication with ContentRegenerationService
- **Parent Notification**: Result callbacks for success and error states
- **State Propagation**: Progress updates reflected in real-time UI
- **Animation Coordination**: Multiple animations synchronized for smooth UX

### Design Philosophy
The dialogs widgets focus on creating confidence-building user experiences during complex AI operations. The RegenerationDialog transforms potentially anxiety-inducing wait times into engaging, informative experiences. The comprehensive error handling ensures users are never left in uncertain states, while the detailed progress tracking provides transparency into AI processing steps. The animation system creates a polished, professional feel that builds trust in the AI capabilities.