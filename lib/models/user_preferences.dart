import 'package:flutter/material.dart' show ThemeMode;
import 'package:json_annotation/json_annotation.dart';

part 'user_preferences.g.dart';

@JsonSerializable()
class UserPreferences {
  // App Preferences
  final ThemeMode themeMode;
  final String language;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;
  
  // Voice Recording Settings
  final AudioQuality audioQuality;
  final bool autoSaveRecordings;
  final bool backgroundRecording;
  final int maxRecordingDuration; // in seconds
  final bool autoUploadAudio;
  final bool autoDeleteOldFiles;
  final bool compressAudio;
  
  // AI/OpenAI Configuration
  final String? openAIApiKey;
  final String aiModel;
  final double temperature;
  final int maxTokens;
  final bool autoGeneratePRD;
  final bool autoGenerateImplementationGuide;
  
  // Privacy & Data Settings
  final bool analyticsEnabled;
  final bool crashReportingEnabled;
  final bool dataSharingEnabled;
  final bool autoBackup;
  final int dataRetentionDays;
  
  // UI Preferences
  final bool compactMode;
  final double fontSize;
  final bool showTutorials;
  final bool quickActionsEnabled;
  
  // Sync Settings
  final bool autoSync;
  final bool syncOnWiFiOnly;
  final int syncFrequencyMinutes;
  
  const UserPreferences({
    this.themeMode = ThemeMode.system,
    this.language = 'en',
    this.notificationsEnabled = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.audioQuality = AudioQuality.high,
    this.autoSaveRecordings = true,
    this.backgroundRecording = false,
    this.maxRecordingDuration = 300,
    this.autoUploadAudio = true,
    this.autoDeleteOldFiles = false,
    this.compressAudio = true,
    this.openAIApiKey,
    this.aiModel = 'gpt-4o-mini',
    this.temperature = 0.7,
    this.maxTokens = 2000,
    this.autoGeneratePRD = true,
    this.autoGenerateImplementationGuide = false,
    this.analyticsEnabled = true,
    this.crashReportingEnabled = true,
    this.dataSharingEnabled = false,
    this.autoBackup = true,
    this.dataRetentionDays = 365,
    this.compactMode = false,
    this.fontSize = 1.0,
    this.showTutorials = true,
    this.quickActionsEnabled = true,
    this.autoSync = true,
    this.syncOnWiFiOnly = false,
    this.syncFrequencyMinutes = 30,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);

  Map<String, dynamic> toJson() => _$UserPreferencesToJson(this);

  UserPreferences copyWith({
    ThemeMode? themeMode,
    String? language,
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
    AudioQuality? audioQuality,
    bool? autoSaveRecordings,
    bool? backgroundRecording,
    int? maxRecordingDuration,
    bool? autoUploadAudio,
    bool? autoDeleteOldFiles,
    bool? compressAudio,
    String? openAIApiKey,
    String? aiModel,
    double? temperature,
    int? maxTokens,
    bool? autoGeneratePRD,
    bool? autoGenerateImplementationGuide,
    bool? analyticsEnabled,
    bool? crashReportingEnabled,
    bool? dataSharingEnabled,
    bool? autoBackup,
    int? dataRetentionDays,
    bool? compactMode,
    double? fontSize,
    bool? showTutorials,
    bool? quickActionsEnabled,
    bool? autoSync,
    bool? syncOnWiFiOnly,
    int? syncFrequencyMinutes,
  }) {
    return UserPreferences(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      audioQuality: audioQuality ?? this.audioQuality,
      autoSaveRecordings: autoSaveRecordings ?? this.autoSaveRecordings,
      backgroundRecording: backgroundRecording ?? this.backgroundRecording,
      maxRecordingDuration: maxRecordingDuration ?? this.maxRecordingDuration,
      autoUploadAudio: autoUploadAudio ?? this.autoUploadAudio,
      autoDeleteOldFiles: autoDeleteOldFiles ?? this.autoDeleteOldFiles,
      compressAudio: compressAudio ?? this.compressAudio,
      openAIApiKey: openAIApiKey ?? this.openAIApiKey,
      aiModel: aiModel ?? this.aiModel,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
      autoGeneratePRD: autoGeneratePRD ?? this.autoGeneratePRD,
      autoGenerateImplementationGuide: autoGenerateImplementationGuide ?? this.autoGenerateImplementationGuide,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      crashReportingEnabled: crashReportingEnabled ?? this.crashReportingEnabled,
      dataSharingEnabled: dataSharingEnabled ?? this.dataSharingEnabled,
      autoBackup: autoBackup ?? this.autoBackup,
      dataRetentionDays: dataRetentionDays ?? this.dataRetentionDays,
      compactMode: compactMode ?? this.compactMode,
      fontSize: fontSize ?? this.fontSize,
      showTutorials: showTutorials ?? this.showTutorials,
      quickActionsEnabled: quickActionsEnabled ?? this.quickActionsEnabled,
      autoSync: autoSync ?? this.autoSync,
      syncOnWiFiOnly: syncOnWiFiOnly ?? this.syncOnWiFiOnly,
      syncFrequencyMinutes: syncFrequencyMinutes ?? this.syncFrequencyMinutes,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserPreferences &&
        other.themeMode == themeMode &&
        other.language == language &&
        other.notificationsEnabled == notificationsEnabled &&
        other.soundEnabled == soundEnabled &&
        other.vibrationEnabled == vibrationEnabled &&
        other.audioQuality == audioQuality &&
        other.autoSaveRecordings == autoSaveRecordings &&
        other.backgroundRecording == backgroundRecording &&
        other.maxRecordingDuration == maxRecordingDuration &&
        other.autoUploadAudio == autoUploadAudio &&
        other.autoDeleteOldFiles == autoDeleteOldFiles &&
        other.compressAudio == compressAudio &&
        other.openAIApiKey == openAIApiKey &&
        other.aiModel == aiModel &&
        other.temperature == temperature &&
        other.maxTokens == maxTokens &&
        other.autoGeneratePRD == autoGeneratePRD &&
        other.autoGenerateImplementationGuide == autoGenerateImplementationGuide &&
        other.analyticsEnabled == analyticsEnabled &&
        other.crashReportingEnabled == crashReportingEnabled &&
        other.dataSharingEnabled == dataSharingEnabled &&
        other.autoBackup == autoBackup &&
        other.dataRetentionDays == dataRetentionDays &&
        other.compactMode == compactMode &&
        other.fontSize == fontSize &&
        other.showTutorials == showTutorials &&
        other.quickActionsEnabled == quickActionsEnabled &&
        other.autoSync == autoSync &&
        other.syncOnWiFiOnly == syncOnWiFiOnly &&
        other.syncFrequencyMinutes == syncFrequencyMinutes;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      themeMode,
      language,
      notificationsEnabled,
      soundEnabled,
      vibrationEnabled,
      audioQuality,
      autoSaveRecordings,
      backgroundRecording,
      maxRecordingDuration,
      autoUploadAudio,
      autoDeleteOldFiles,
      compressAudio,
      openAIApiKey,
      aiModel,
      temperature,
      maxTokens,
      autoGeneratePRD,
      autoGenerateImplementationGuide,
      analyticsEnabled,
      crashReportingEnabled,
      dataSharingEnabled,
      autoBackup,
      dataRetentionDays,
      compactMode,
      fontSize,
      showTutorials,
      quickActionsEnabled,
      autoSync,
      syncOnWiFiOnly,
      syncFrequencyMinutes,
    ]);
  }
}

enum AudioQuality {
  @JsonValue('low')
  low,
  @JsonValue('medium')
  medium,
  @JsonValue('high')
  high,
  @JsonValue('lossless')
  lossless,
}



extension AudioQualityExtension on AudioQuality {
  String get displayName {
    switch (this) {
      case AudioQuality.low:
        return 'Low (64 kbps)';
      case AudioQuality.medium:
        return 'Medium (128 kbps)';
      case AudioQuality.high:
        return 'High (256 kbps)';
      case AudioQuality.lossless:
        return 'Lossless (WAV)';
    }
  }

  String get description {
    switch (this) {
      case AudioQuality.low:
        return 'Smaller file size, lower quality';
      case AudioQuality.medium:
        return 'Balanced size and quality';
      case AudioQuality.high:
        return 'High quality, larger files';
      case AudioQuality.lossless:
        return 'Best quality, largest files';
    }
  }
}

extension ThemeModeExtension on ThemeMode {
  String get displayName {
    switch (this) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  String get jsonValue {
    switch (this) {
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
    }
  }

  static ThemeMode fromJsonValue(String value) {
    switch (value) {
      case 'system':
        return ThemeMode.system;
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
