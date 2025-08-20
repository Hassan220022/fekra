# Recording Screen

## Purpose
The recording screen provides a comprehensive voice recording interface that captures user ideas through high-quality audio recording. This screen manages the complete recording lifecycle from initial setup through final processing, featuring real-time visual feedback and robust error handling.

## User Journey

### Recording Workflow
1. **Screen entry**: Navigate from main app via floating action button
2. **Recording setup**: Initialize microphone and prepare for recording
3. **Active recording**: Capture voice with visual feedback and controls
4. **Recording management**: Pause, resume, or stop recording as needed
5. **Completion handling**: Process recording and navigate to transcription

### State Flow
```
RecordingScreen
├── Idle State → Ready to record
├── Recording State → Active recording with controls
│   ├── Pause → Paused state with resume option
│   ├── Resume → Return to recording
│   └── Stop → Complete recording
├── Stopped State → Recording complete
└── Error State → Error handling with retry options
```

## Key Features

### Voice Recording (`recording_screen.dart`)
- **High-quality recording**: Professional audio capture with configurable quality
- **Real-time feedback**: Live waveform visualization during recording
- **Recording controls**: Start, stop, pause, and resume functionality
- **Duration tracking**: Real-time recording duration display
- **Visual indicators**: Clear status indicators for all recording states

### User Interface
- **Dynamic backgrounds**: Background color changes based on recording state
- **Waveform visualization**: Live audio waveform display during recording
- **Recording timer**: Prominent duration display with real-time updates
- **State-appropriate controls**: Context-sensitive button layouts
- **Instructional guidance**: Clear instructions for each recording state

### Recording Management
- **Session handling**: Complete recording session management
- **File management**: Automatic file naming and storage
- **Quality control**: Configurable audio quality settings
- **Error recovery**: Robust error handling with user feedback

## Dependencies

### Audio Services
- `VoiceRecorderService`: Core audio recording functionality
- Platform-specific audio capture implementation
- Audio session management and permissions

### UI Components
- `RecordingButton`: Central recording control with state-specific appearance
- `RecordingTimer`: Real-time duration display
- `WaveformVisualizer`: Live audio visualization
- `LoadingOverlay`: Processing state feedback

### Navigation
- `TranscriptionScreen`: Next step in the idea creation flow
- Result passing for downstream processing

## UI Patterns

### Visual State System
- **Color-coded states**: Different background colors for each recording state
  - Idle: Default app background
  - Recording: Subtle red tint indicating active recording
  - Paused: Yellow tint for paused state
  - Error: Red tint for error states

### Recording Controls
- **Central recording button**: Large, prominent microphone button with state-specific styling
- **Action buttons**: Context-sensitive cancel and stop buttons
- **Visual feedback**: Haptic feedback and button animations
- **Accessibility**: Full accessibility support for all controls

### Status Display
- **Recording timer**: Large, easy-to-read time display
- **Status text**: Clear textual status for current recording state
- **Waveform display**: Real-time audio visualization
- **Progress indicators**: Visual progress for processing operations

## State Management

### Recording State Machine
```dart
_RecordingScreenState
├── _recordingState: RecordingState
│   ├── idle: Ready to start recording
│   ├── recording: Active recording in progress
│   ├── paused: Recording temporarily paused
│   ├── stopped: Recording completed
│   └── error: Error state with recovery options
├── _recordingDuration: Duration
├── _isLoading: bool
└── VoiceRecorderService integration
```

### State Transitions
```
idle → recording (start button)
recording → paused (pause button)
paused → recording (resume button)
recording → stopped (stop button)
any state → error (on failure)
error → idle (after recovery)
```

### Data Flow
1. **Initialize service** → Set up recording service and listeners
2. **User interaction** → Handle recording control actions
3. **State updates** → Update UI based on recording state changes
4. **Duration tracking** → Real-time timer updates
5. **Completion handling** → Process finished recording and navigate

## Navigation

### Entry Points
- **Home screen FAB**: Primary entry point from main interface
- **Deep linking**: Direct recording access via app links
- **Quick actions**: Platform-specific quick action shortcuts

### Exit Points
- **Successful recording** → TranscriptionScreen for processing
- **Cancellation** → Return to previous screen
- **Error recovery** → Back to home or retry recording

### Navigation Patterns
- **Modal presentation**: Full-screen modal recording experience
- **Result passing**: Pass recording session to transcription screen
- **Stack management**: Proper navigation stack handling

## Functionality

### Audio Recording
- **High-quality capture**: Configurable audio quality settings
- **Real-time monitoring**: Live audio level monitoring
- **File management**: Automatic temporary file creation and cleanup
- **Session persistence**: Handle app backgrounding during recording

### Recording Controls
- **Start/Stop**: Primary recording control functionality
- **Pause/Resume**: Temporary pause capability for long recordings
- **Cancel**: Safe cancellation with confirmation dialog
- **Duration limits**: Configurable maximum recording duration

### Error Handling
- **Permission errors**: Handle microphone permission issues
- **Hardware errors**: Graceful handling of audio hardware problems
- **Storage errors**: Handle insufficient storage space
- **Interruption handling**: Handle phone calls and other audio interruptions

## Performance Considerations

### Audio Optimization
- **Efficient encoding**: Real-time audio encoding with optimal settings
- **Memory management**: Efficient memory usage during long recordings
- **Background processing**: Handle recording during app backgrounding
- **Battery optimization**: Minimize battery usage during recording

### UI Performance
- **Smooth animations**: 60fps waveform and UI animations
- **Responsive controls**: Immediate response to user interactions
- **Efficient rendering**: Optimized waveform visualization rendering
- **State management**: Efficient state updates and UI rebuilds

### Resource Management
- **Service lifecycle**: Proper recording service initialization and cleanup
- **File cleanup**: Automatic cleanup of temporary recording files
- **Memory monitoring**: Monitor memory usage during long recordings
- **Stream management**: Proper audio stream handling and disposal

## Recording Service Integration

### VoiceRecorderService Interface
```dart
VoiceRecorderService
├── recordingStateStream: Stream<RecordingState>
├── recordingDurationStream: Stream<Duration>
├── Methods:
│   ├── startRecording(): Future<void>
│   ├── stopRecording(): Future<RecordingSession?>
│   ├── pauseRecording(): Future<void>
│   ├── resumeRecording(): Future<void>
│   └── cancelRecording(): Future<void>
└── RecordingSession output with file path and metadata
```

### Session Management
- **Recording sessions**: Complete recording session data structure
- **Metadata capture**: Recording duration, file size, and quality info
- **File organization**: Structured file storage and naming
- **Cleanup handling**: Automatic cleanup of failed or cancelled recordings

## Error Handling

### Permission Management
- **Microphone permissions**: Request and handle microphone access
- **Storage permissions**: Ensure sufficient storage access
- **Permission recovery**: Guide users through permission grant process
- **Graceful degradation**: Handle permission denial appropriately

### Hardware Issues
- **Audio device errors**: Handle missing or faulty audio hardware
- **Interruption handling**: Handle phone calls and other audio interruptions
- **Quality degradation**: Adapt to hardware limitations
- **Device compatibility**: Handle different device capabilities

### User Experience Errors
- **Clear error messages**: User-friendly error descriptions
- **Recovery options**: Clear paths to resolve recording issues
- **Retry mechanisms**: Easy retry for failed recordings
- **Help resources**: Access to help for recording problems

## Security & Privacy

### Data Protection
- **Local storage**: Secure local storage of recording files
- **Temporary files**: Automatic cleanup of temporary recording data
- **Access control**: Proper access control for recording files
- **Encryption**: Optional encryption for sensitive recordings

### Privacy Compliance
- **Permission transparency**: Clear explanation of microphone usage
- **Data retention**: Appropriate data retention policies
- **User control**: User control over recording data
- **Consent management**: Proper consent for audio recording

## Future Enhancements

### Advanced Features
- **Background recording**: Continue recording when app is backgrounded
- **Multi-segment recording**: Support for multiple recording segments
- **Live transcription**: Real-time transcription during recording
- **Audio effects**: Real-time audio processing and enhancement

### Quality Improvements
- **Noise reduction**: Real-time noise reduction during recording
- **Audio normalization**: Automatic audio level normalization
- **Quality adaptation**: Adaptive quality based on content and duration
- **Compression optimization**: Intelligent audio compression

### Integration Features
- **Cloud backup**: Automatic cloud backup of recordings
- **Sharing options**: Direct sharing of recordings before transcription
- **Collaboration**: Multi-user recording sessions
- **External microphones**: Support for external microphone devices