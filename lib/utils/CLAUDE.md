# Utils Folder Documentation

## Purpose
The `utils/` folder contains utility classes and helper functions that provide common functionality across the Fekra application. These utilities handle core concerns like error management, validation, file operations, environment configuration, and data formatting.

## Key Components

### Core Utilities
- **app_error.dart** - Centralized error handling with typed exceptions for different error categories (authentication, recording, transcription, AI processing, network, storage, unknown)
- **error_handler.dart** - Error handling service that processes AppError objects, displays user-friendly messages, and provides retry mechanisms
- **logger.dart** - Application-wide logging service with structured logging levels (debug, info, warning, error) and specialized logging for API calls and user actions
- **validators.dart** - Comprehensive form validation utilities for email, password, names, idea titles, transcripts, categories, URLs, audio files, and file sizes

### Data & File Management
- **file_utils.dart** - File system operations including directory management, file operations (copy, move, delete), MIME type detection, audio format validation, and storage space management
- **date_utils.dart** - Date and time formatting utilities with relative time formatting, smart date display, duration formatting, and date range calculations
- **color_utils.dart** - Color manipulation utilities for parsing hex colors, color conversion, contrast calculation, and color lightening/darkening

### Configuration & Environment
- **env_config.dart** - Environment variable management for Supabase configuration, OpenAI API keys, OAuth settings, and debug mode configuration with validation

### Testing & Debug Utilities
- **backend_validation_runner.dart** - Backend validation and testing utilities
- **supabase_debug_console.dart** - Debug console for Supabase operations
- **supabase_mcp_alternative.dart** - Alternative Supabase MCP implementations
- **supabase_setup_validator.dart** - Supabase configuration validation
- **supabase_test_runner.dart** - Test runner for Supabase functionality
- **manual_backend_test.dart** - Manual testing utilities for backend operations

### Index & Exports
- **index.dart** - Central export file for main utilities (excludes testing/debug utilities)

## Organization Pattern

### Functional Grouping
1. **Error Management**: `app_error.dart`, `error_handler.dart`
2. **Validation**: `validators.dart`
3. **System Utilities**: `file_utils.dart`, `date_utils.dart`, `color_utils.dart`
4. **Configuration**: `env_config.dart`
5. **Logging**: `logger.dart`
6. **Testing/Debug**: All `supabase_*` and `*_test*` files

### Export Strategy
- Main utilities are exported through `index.dart` for clean imports
- Testing and debug utilities are kept separate and imported directly when needed
- Generated files (`.g.dart`) are kept alongside their source files

## Usage Patterns

### Error Handling Pattern
```dart
// Creating typed errors
final error = AppError.recording(
  message: 'Failed to start recording',
  details: 'Microphone permission denied',
  isRetryable: true,
);

// Handling errors with user feedback
ErrorHandler.handleError(error, context: context);
```

### Validation Pattern
```dart
// Form validation
String? emailError = Validators.validateEmail(email);
String? passwordError = Validators.validatePassword(password);

// Audio file validation
String? audioError = Validators.validateAudioFile(filePath);
String? sizeError = Validators.validateFileSize(fileSize, 10); // 10MB limit
```

### File Operations Pattern
```dart
// File management
final audioDir = await FileUtils.getAudioDirectory();
final fileName = FileUtils.generateAudioFileName();
final fileSize = await FileUtils.getFileSizeMB(filePath);

// File validation
bool isSupported = FileUtils.isSupportedAudioFormat(filePath);
```

### Date Formatting Pattern
```dart
// Smart date formatting
String smartDate = AppDateUtils.formatSmart(dateTime);
String relativeTime = AppDateUtils.formatRelativeTime(dateTime);
String duration = AppDateUtils.formatRecordingDuration(recordingDuration);
```

### Environment Configuration Pattern
```dart
// Environment access
String supabaseUrl = EnvConfig.supabaseUrl;
bool isConfigured = EnvConfig.isConfigured;

// Configuration validation
EnvConfig.validateConfig(); // Throws if missing required config
Map<String, String> summary = EnvConfig.getConfigSummary();
```

### Logging Pattern
```dart
// Structured logging
AppLogger.info('User action performed');
AppLogger.error('Operation failed', error, stackTrace);

// Specialized logging
AppLogger.logApiCall('/api/ideas', 'POST', data: requestData);
AppLogger.logUserAction('record_idea', context: {'duration': '30s'});
```

## Duplication Check
- **No duplicate functionality detected** - Each utility has a distinct purpose
- **Color utilities** are focused on UI/display concerns vs data validation
- **Date utilities** provide comprehensive date/time handling without overlap
- **File utilities** cover different aspects (validation vs operations vs paths)
- **Validation utilities** are centralized to avoid scattered validation logic

## Dependencies
- **External**: `flutter_dotenv`, `json_annotation`, `logging`, `path_provider`, `mime`, `intl`
- **Internal**: `constants/app_constants.dart` for file format constants
- **Cross-cutting**: Error types and logging are used throughout the application

## Best Practices Observed
1. **Typed Errors**: Using structured error types with user-friendly messages
2. **Comprehensive Validation**: Covering all input validation needs in one place
3. **Environment Safety**: Validating configuration at startup
4. **Null Safety**: All utilities properly handle null inputs
5. **Separation of Concerns**: Testing utilities kept separate from production code
6. **Resource Management**: File utilities include cleanup and storage management
7. **User Experience**: Error handling includes retry mechanisms and user-friendly messages