# Recording Widgets

## Purpose
The recording widgets module provides comprehensive audio recording UI components with real-time visual feedback, timer functionality, and recording state management for capturing user voice input and idea transcription workflows.

## Component Architecture

### Core Components
- **RecordingButton**: Animated recording control button with state-based styling and gesture handling
- **RecordingTimer**: Duration display component with recording indicator and tabular figure formatting
- **WaveformVisualizer**: Real-time audio waveform visualization with animated amplitude bars

### Recording Interface System
```
Recording UI Composition:
├── RecordingButton (primary control)
│   ├── Gesture Detection (tap, hold)
│   ├── State-Based Icons (mic, pause, play)
│   ├── Gradient Styling (color-coded)
│   └── Pulse Animations (recording feedback)
├── RecordingTimer (duration tracking)
│   ├── Formatted Time Display
│   ├── Recording Dot Indicator
│   └── Tabular Figure Typography
└── WaveformVisualizer (audio feedback)
    ├── Animated Bar Heights
    ├── Real-Time Amplitude Response
    └── Natural Waveform Patterns
```

## Reusability

### High Reusability Components
- **RecordingButton**: Configurable size, callbacks, and state management for any recording context
- **RecordingTimer**: Universal timer display for any duration-based interface
- **WaveformVisualizer**: Adaptable audio visualization with customizable appearance

### Configuration Options
- **Button Customization**: Size adjustment, custom callbacks, state override options
- **Timer Styling**: Custom text styles, color schemes, and formatting options
- **Waveform Customization**: Bar count, height, color, and animation parameters

## Dependencies

### External Dependencies
- `TickerProviderStateMixin` for animation lifecycle management
- Flutter animation system (AnimationController, Tween)
- Audio amplitude data from recording services

### Internal Dependencies
- `VoiceRecorderService` for recording state enums and management
- `AppDateUtils` for consistent time formatting
- `AppColors` for recording-specific color schemes (recordingActive, waveform)
- Random number generation for realistic waveform simulation

## UI Patterns

### Visual Design
- **State-Based Gradients**: Dynamic gradient backgrounds based on recording state
- **Pulsing Animations**: Breathing effects during active recording
- **Natural Waveforms**: Center-weighted amplitude distribution for realistic appearance
- **Responsive Feedback**: Immediate visual response to user interactions

### Interaction Patterns
- **Gesture Recognition**: Tap down/up detection with scale animations
- **State Transitions**: Smooth transitions between recording states (idle, recording, paused)
- **Visual Feedback**: Color-coded states with appropriate iconography
- **Progressive Disclosure**: Waveform appears only during active recording

## State Management

### RecordingButton State Management
- **Recording State**: External state management via VoiceRecorderService enums
- **Animation State**: Internal animation controllers for pulse and scale effects
- **Gesture State**: Touch interaction state with visual feedback
- **Visual State**: Dynamic styling based on current recording status

### WaveformVisualizer State Management
- **Animation State**: Continuous animation loop during recording
- **Amplitude State**: Dynamic bar height calculation based on audio input
- **Bar State**: Individual bar height management with smooth transitions
- **Recording State**: Start/stop animation coordination with recording status

### RecordingTimer State Management
- **Duration State**: External duration tracking from parent components
- **Display State**: Formatted time presentation with tabular figures
- **Indicator State**: Animated dot visibility based on recording status
- **Animation State**: Pulsing dot animation during active recording

## Composition

### Recording State Flow
```dart
Recording State Management:
├── VoiceRecorderService.RecordingState
│   ├── idle → Default mic icon, primary color
│   ├── recording → Pause icon, recording color, pulse animation
│   ├── paused → Play icon, warning color
│   ├── stopped → Mic icon, primary color
│   └── error → Mic icon, error color
├── User Interactions
│   ├── Tap → State transition (start/pause/resume)
│   ├── Visual Feedback → Scale animation
│   └── State Callbacks → Parent notification
└── Visual Updates
    ├── Icon Changes
    ├── Color Transitions
    └── Animation Start/Stop
```

### Animation Coordination
```dart
RecordingButton Animations:
├── Pulse Animation (recording state)
│   ├── Duration: 1000ms
│   ├── Range: 1.0 to 1.2 scale
│   ├── Curve: easeInOut
│   └── Repeat: infinite during recording
├── Scale Animation (user interaction)
│   ├── Duration: 150ms
│   ├── Range: 1.0 to 0.95 scale
│   ├── Trigger: tap down/up
│   └── Auto-reverse: true
└── Shadow/Glow Effects
    ├── Dynamic blur radius
    ├── Color-matched glow
    └── Amplitude-based intensity
```

### Waveform Generation System
```dart
WaveformVisualizer Pattern:
├── Bar Height Calculation
│   ├── Base Amplitude (from audio input)
│   ├── Random Variation (natural feel)
│   ├── Center Weighting (realistic distribution)
│   └── Clamping (0.1 to 1.0 range)
├── Animation Loop
│   ├── 100ms update interval
│   ├── Smooth height transitions
│   └── Continuous during recording
└── Visual Rendering
    ├── Rounded rectangle bars
    ├── Consistent spacing
    └── Color-coded appearance
```

### Component Integration
```dart
Complete Recording Interface:
├── Header Section
│   ├── Recording Instructions
│   └── Status Indicators
├── Central Recording Area
│   ├── RecordingButton (primary control)
│   ├── WaveformVisualizer (audio feedback)
│   └── RecordingTimer (duration display)
├── Controls Section
│   ├── Secondary Actions
│   └── Recording Management
└── State Coordination
    ├── Shared Recording State
    ├── Synchronized Animations
    └── Consistent Visual Feedback
```

### Cross-Component Synchronization
- **Shared State**: All components respond to same RecordingState enum
- **Animation Coordination**: Waveform and button animations start/stop together
- **Visual Consistency**: Matching color schemes across all recording components
- **Callback Delegation**: Button interactions trigger state changes in service layer

### Usage Patterns

#### Basic Recording Interface
```dart
Column([
  RecordingTimer(
    duration: recordingDuration,
    isRecording: recordingState == RecordingState.recording,
  ),
  WaveformVisualizer(
    isRecording: recordingState == RecordingState.recording,
    amplitude: currentAmplitude,
  ),
  RecordingButton(
    recordingState: currentRecordingState,
    onStartRecording: () => recorderService.startRecording(),
    onStopRecording: () => recorderService.stopRecording(),
    onPauseRecording: () => recorderService.pauseRecording(),
    onResumeRecording: () => recorderService.resumeRecording(),
  ),
])
```

#### Custom Styled Recording
```dart
RecordingButton(
  size: 120, // Custom size
  recordingState: state,
  // ... callbacks
)

WaveformVisualizer(
  height: 80,
  barCount: 30,
  color: AppColors.accent,
  isRecording: isActive,
  amplitude: audioLevel,
)
```

### Design Philosophy
The recording widgets prioritize immediate visual feedback and intuitive interaction patterns. The combination of state-based styling, smooth animations, and real-time audio visualization creates an engaging recording experience that builds user confidence. The modular design allows for flexible composition while maintaining visual consistency. The emphasis on natural, organic animations (waveforms, pulsing) creates a more human-feeling interface that reduces the technical barrier of voice recording.