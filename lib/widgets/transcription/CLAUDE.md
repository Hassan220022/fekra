# Transcription Widgets

## Purpose
The transcription widgets module provides advanced transcript editing and management components with confidence tracking, validation, change detection, and real-time feedback for processing audio transcription results and user content editing workflows.

## Component Architecture

### Core Components
- **TranscriptionEditor**: Comprehensive transcript editing interface with confidence indicators, validation, and change tracking

### Editor Architecture
```
TranscriptionEditor Structure:
├── Confidence Header (when transcription available)
│   ├── Confidence Indicator (icon, color, percentage)
│   ├── Status Message (high/medium/low confidence)
│   └── Retry Action Button
├── Text Editor Container
│   ├── Editor Header (edit mode indicator, unsaved changes badge)
│   ├── Rich Text Field (multi-line, expandable)
│   └── Validation Integration
├── Statistics and Actions Footer
│   ├── Content Stats (word count, character count, duration)
│   ├── Action Buttons (clear, focus)
│   └── Change Indicators
└── State Management Layer
    ├── Change Detection
    ├── Validation Tracking
    └── Sync Status
```

## Reusability

### High Reusability Features
- **Flexible Input Sources**: Supports TranscriptionResult objects or plain text initialization
- **Configurable Editing**: Toggle between read-only and editable modes
- **Optional Statistics**: Show/hide statistics and action controls
- **Validation Integration**: Built-in validator support with custom validation rules

### Configuration Options
- **Content Sources**: TranscriptionResult with confidence data or simple text input
- **Editing Modes**: Full editing, read-only, or validation-only modes
- **Display Options**: Toggle statistics, actions, and confidence indicators
- **Callback Integration**: Text change notifications and retry functionality

## Dependencies

### External Dependencies
- Flutter form validation system
- TextEditingController and FocusNode for text management

### Internal Dependencies
- `TranscriptionResult` model for confidence and metadata tracking
- `Validators.validateTranscript` for content validation
- `AppConstants` and `AppColors` for consistent theming
- Dialog system for confirmation interactions

## UI Patterns

### Visual Design
- **Confidence Visualization**: Color-coded confidence indicators with appropriate iconography
- **Change Tracking**: Visual indicators for unsaved changes with warning styling
- **Progressive Enhancement**: Additional features appear based on available data
- **Content-Aware Layout**: Dynamic layout based on transcription availability and confidence

### Interaction Patterns
- **Real-Time Validation**: Immediate feedback on content changes
- **Change Detection**: Visual indicators for modified content
- **Confirmation Dialogs**: Clear text confirmation with undo protection
- **Focus Management**: Programmatic focus control for editing workflows

## State Management

### TranscriptionEditor State Management
- **Text State**: TextEditingController with change detection and validation
- **Change Tracking**: Comparison between original and current content
- **Validation State**: Real-time validation with error feedback
- **Focus State**: FocusNode management for programmatic focus control
- **Sync State**: Tracking of saved vs. unsaved changes

### Content Validation System
```dart
Validation Pipeline:
├── Text Change Detection
│   ├── Compare with original content
│   ├── Update unsaved changes flag
│   └── Trigger validation
├── Validation Execution
│   ├── Validators.validateTranscript()
│   ├── Content length checks
│   └── Format validation
├── Visual Feedback
│   ├── Border color changes
│   ├── Error message display
│   └── Warning indicators
└── Parent Notification
    ├── Change callbacks
    └── Validation results
```

### Confidence Assessment System
```dart
Confidence Level Mapping:
├── High Confidence (>80%)
│   ├── Success color (green)
│   ├── Check circle icon
│   └── "High confidence transcription"
├── Medium Confidence (40-80%)
│   ├── Warning color (orange)
│   ├── Warning amber icon
│   └── "Medium confidence transcription"
├── Low Confidence (<40%)
│   ├── Error color (red)
│   ├── Error outline icon
│   └── "Low confidence transcription"
└── No Transcription
    ├── Secondary color (gray)
    ├── Help outline icon
    └── "No transcription"
```

## Composition

### Editor Layout Structure
```dart
TranscriptionEditor Layout:
├── Column Container (full height)
│   ├── Confidence Header (conditional)
│   │   ├── Confidence Indicator Card
│   │   ├── Confidence Percentage
│   │   ├── Status Description
│   │   └── Retry Button
│   ├── Text Editor Container
│   │   ├── Editor Header Bar
│   │   │   ├── Edit Mode Indicator
│   │   │   ├── Status Icon
│   │   │   └── Unsaved Changes Badge
│   │   ├── Text Input Field
│   │   │   ├── Multi-line Support
│   │   │   ├── Expandable Height
│   │   │   └── Validation Integration
│   │   └── Border Styling (change-aware)
│   └── Statistics Footer (conditional)
│       ├── Content Statistics
│       │   ├── Word Count Chip
│       │   ├── Character Count Chip
│       │   └── Duration Chip
│       └── Action Buttons
│           ├── Clear Text Button
│           └── Focus Editor Button
└── Change Warning (conditional)
    ├── Warning Container
    ├── Info Message
    └── Regeneration Prompt
```

### State Synchronization
```dart
Content Synchronization Flow:
1. Initial Load
   ├── Set text from TranscriptionResult or initialText
   ├── Initialize change tracking
   └── Setup validation
2. User Edits
   ├── Detect text changes
   ├── Compare with original
   ├── Update unsaved changes flag
   └── Notify parent via callback
3. External Updates
   ├── Receive new TranscriptionResult
   ├── Compare with current content
   ├── Update if different
   └── Reset change tracking
4. Save Operations
   ├── Mark content as saved
   ├── Update original content reference
   └── Clear unsaved changes flag
```

### Validation Integration
```dart
Validation System:
├── Real-Time Validation
│   ├── Text change listener
│   ├── Validator execution
│   └── Visual feedback
├── Content Rules
│   ├── Minimum length requirements
│   ├── Maximum length limits
│   └── Content format validation
├── Visual Indicators
│   ├── Border color changes
│   ├── Error text display
│   └── Warning styling
└── State Communication
    ├── Validation results to parent
    └── Error state propagation
```

### Cross-Component Integration
- **Form Integration**: Seamless integration with larger form contexts
- **Service Communication**: Direct integration with transcription services
- **Validation Coordination**: Works with app-wide validation patterns
- **State Management**: Compatible with various state management approaches

### Usage Patterns

#### Basic Transcript Editing
```dart
TranscriptionEditor(
  transcriptionResult: audioTranscriptionResult,
  onTextChanged: (text) => updateTranscript(text),
  onRetryTranscription: () => retryAudioProcessing(),
  isEditable: true,
  showStats: true,
)
```

#### Simple Text Editor Mode
```dart
TranscriptionEditor(
  initialText: existingContent,
  onTextChanged: (text) => saveContent(text),
  isEditable: true,
  showStats: false,
)
```

#### Read-Only Display
```dart
TranscriptionEditor(
  transcriptionResult: finalTranscript,
  isEditable: false,
  showStats: true,
)
```

### Public API Methods
```dart
TranscriptionEditor Public Interface:
├── setText(String text) → Programmatic text setting
├── String get text → Current text content
├── bool get hasUnsavedChanges → Change detection
└── markAsSaved() → Reset change tracking
```

### Design Philosophy
The transcription widgets focus on building user confidence in AI-generated content while providing powerful editing capabilities. The confidence indicators help users understand the reliability of transcribed content, while the comprehensive change tracking ensures no work is lost. The validation system provides immediate feedback, and the statistics help users understand their content. The component balances simplicity for basic use cases with advanced features for power users, making transcript editing both accessible and powerful.