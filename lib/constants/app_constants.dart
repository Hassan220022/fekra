class AppConstants {
  // App Information
  static const String appName = 'Fekra';
  static const String appVersion = '1.0.0';
  
  // API Endpoints
  static const String openAIBaseUrl = 'https://api.openai.com/v1';
  static const String whisperEndpoint = '/audio/transcriptions';
  static const String chatCompletionsEndpoint = '/chat/completions';
  
  // Audio Configuration
  static const int maxRecordingDurationSeconds = 300; // 5 minutes
  static const int maxAudioFileSizeMB = 25; // Whisper API limit
  static const List<String> supportedAudioFormats = [
    'mp3', 'mp4', 'mpeg', 'mpga', 'm4a', 'wav', 'webm'
  ];
  
  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
  
  // Storage Keys
  static const String userPrefsKey = 'user_preferences';
  static const String authTokenKey = 'auth_token';
  static const String lastSyncKey = 'last_sync_timestamp';
  
  // Error Messages
  static const String networkErrorMessage = 'Please check your internet connection and try again.';
  static const String genericErrorMessage = 'Something went wrong. Please try again.';
  static const String permissionDeniedMessage = 'Permission denied. Please enable the required permissions in settings.';
  
  // Success Messages
  static const String ideaSavedMessage = 'Idea saved successfully!';
  static const String transcriptionCompleteMessage = 'Transcription completed successfully!';
  static const String prdGeneratedMessage = 'PRD generated successfully!';
}