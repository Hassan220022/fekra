import 'package:flutter/material.dart';
import '../models/user_preferences.dart';
import '../repositories/settings_repository.dart';
import '../utils/logger.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository;
  
  UserPreferences _preferences = const UserPreferences();
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _storageStats;

  SettingsProvider(this._repository);

  // Getters
  UserPreferences get preferences => _preferences;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get storageStats => _storageStats;

  // Theme getters
  ThemeMode get themeMode => _preferences.themeMode;
  String get language => _preferences.language;
  bool get notificationsEnabled => _preferences.notificationsEnabled;
  bool get soundEnabled => _preferences.soundEnabled;
  bool get vibrationEnabled => _preferences.vibrationEnabled;

  // Audio getters
  AudioQuality get audioQuality => _preferences.audioQuality;
  bool get autoSaveRecordings => _preferences.autoSaveRecordings;
  bool get backgroundRecording => _preferences.backgroundRecording;
  int get maxRecordingDuration => _preferences.maxRecordingDuration;

  // AI getters
  String? get openAIApiKey => _preferences.openAIApiKey;
  String get aiModel => _preferences.aiModel;
  double get temperature => _preferences.temperature;
  int get maxTokens => _preferences.maxTokens;
  bool get autoGeneratePRD => _preferences.autoGeneratePRD;
  bool get autoGenerateImplementationGuide => _preferences.autoGenerateImplementationGuide;

  // Privacy getters
  bool get analyticsEnabled => _preferences.analyticsEnabled;
  bool get crashReportingEnabled => _preferences.crashReportingEnabled;
  bool get dataSharingEnabled => _preferences.dataSharingEnabled;
  bool get autoBackup => _preferences.autoBackup;

  // UI getters
  bool get compactMode => _preferences.compactMode;
  double get fontSize => _preferences.fontSize;
  bool get showTutorials => _preferences.showTutorials;
  bool get quickActionsEnabled => _preferences.quickActionsEnabled;

  /// Load user preferences
  Future<void> loadPreferences(String userId) async {
    try {
      _setLoading(true);
      _clearError();
      
      AppLogger.info('Loading preferences for user: $userId');
      _preferences = await _repository.getUserPreferences(userId);
      
      AppLogger.info('Preferences loaded successfully');
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load preferences', e, stackTrace);
      _setError('Failed to load preferences: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Save current preferences
  Future<void> savePreferences(String userId) async {
    try {
      _setLoading(true);
      _clearError();
      
      AppLogger.info('Saving preferences for user: $userId');
      await _repository.saveUserPreferences(userId, _preferences);
      
      AppLogger.info('Preferences saved successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to save preferences', e, stackTrace);
      _setError('Failed to save preferences: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Update theme mode
  Future<void> updateThemeMode(String userId, ThemeMode themeMode) async {
    _preferences = _preferences.copyWith(themeMode: themeMode);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update language
  Future<void> updateLanguage(String userId, String language) async {
    _preferences = _preferences.copyWith(language: language);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update notifications enabled
  Future<void> updateNotificationsEnabled(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(notificationsEnabled: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update sound enabled
  Future<void> updateSoundEnabled(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(soundEnabled: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update vibration enabled
  Future<void> updateVibrationEnabled(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(vibrationEnabled: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update audio quality
  Future<void> updateAudioQuality(String userId, AudioQuality quality) async {
    _preferences = _preferences.copyWith(audioQuality: quality);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update auto save recordings
  Future<void> updateAutoSaveRecordings(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(autoSaveRecordings: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update background recording
  Future<void> updateBackgroundRecording(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(backgroundRecording: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update max recording duration
  Future<void> updateMaxRecordingDuration(String userId, int duration) async {
    _preferences = _preferences.copyWith(maxRecordingDuration: duration);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update OpenAI API key
  Future<void> updateOpenAIApiKey(String userId, String? apiKey) async {
    _preferences = _preferences.copyWith(openAIApiKey: apiKey);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update AI model
  Future<void> updateAIModel(String userId, String model) async {
    _preferences = _preferences.copyWith(aiModel: model);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update temperature
  Future<void> updateTemperature(String userId, double temperature) async {
    _preferences = _preferences.copyWith(temperature: temperature);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update max tokens
  Future<void> updateMaxTokens(String userId, int maxTokens) async {
    _preferences = _preferences.copyWith(maxTokens: maxTokens);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update auto generate PRD
  Future<void> updateAutoGeneratePRD(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(autoGeneratePRD: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update auto generate implementation guide
  Future<void> updateAutoGenerateImplementationGuide(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(autoGenerateImplementationGuide: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update analytics enabled
  Future<void> updateAnalyticsEnabled(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(analyticsEnabled: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update crash reporting enabled
  Future<void> updateCrashReportingEnabled(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(crashReportingEnabled: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update data sharing enabled
  Future<void> updateDataSharingEnabled(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(dataSharingEnabled: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update auto backup
  Future<void> updateAutoBackup(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(autoBackup: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update compact mode
  Future<void> updateCompactMode(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(compactMode: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update font size
  Future<void> updateFontSize(String userId, double fontSize) async {
    _preferences = _preferences.copyWith(fontSize: fontSize);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update show tutorials
  Future<void> updateShowTutorials(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(showTutorials: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Update quick actions enabled
  Future<void> updateQuickActionsEnabled(String userId, bool enabled) async {
    _preferences = _preferences.copyWith(quickActionsEnabled: enabled);
    notifyListeners();
    await savePreferences(userId);
  }

  /// Load storage statistics
  Future<void> loadStorageStats(String userId) async {
    try {
      AppLogger.info('Loading storage stats for user: $userId');
      if (_repository is SupabaseSettingsRepository) {
        _storageStats = await _repository.getUserStorageStats(userId);
        notifyListeners();
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load storage stats', e, stackTrace);
    }
  }

  /// Export user data
  Future<Map<String, dynamic>> exportUserData(String userId) async {
    try {
      AppLogger.info('Exporting user data for user: $userId');
      return await _repository.exportUserData(userId);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to export user data', e, stackTrace);
      rethrow;
    }
  }

  /// Clear user cache
  Future<void> clearUserCache(String userId) async {
    try {
      AppLogger.info('Clearing user cache for user: $userId');
      await _repository.clearUserCache(userId);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to clear user cache', e, stackTrace);
      rethrow;
    }
  }

  /// Reset preferences to defaults
  Future<void> resetToDefaults(String userId) async {
    _preferences = const UserPreferences();
    notifyListeners();
    await savePreferences(userId);
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
