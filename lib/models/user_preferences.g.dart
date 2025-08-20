// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPreferences _$UserPreferencesFromJson(Map<String, dynamic> json) =>
    UserPreferences(
      themeMode: $enumDecodeNullable(_$ThemeModeEnumMap, json['themeMode']) ??
          ThemeMode.system,
      language: json['language'] as String? ?? 'en',
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      audioQuality:
          $enumDecodeNullable(_$AudioQualityEnumMap, json['audioQuality']) ??
              AudioQuality.high,
      autoSaveRecordings: json['autoSaveRecordings'] as bool? ?? true,
      backgroundRecording: json['backgroundRecording'] as bool? ?? false,
      maxRecordingDuration:
          (json['maxRecordingDuration'] as num?)?.toInt() ?? 300,
      autoUploadAudio: json['autoUploadAudio'] as bool? ?? true,
      autoDeleteOldFiles: json['autoDeleteOldFiles'] as bool? ?? false,
      compressAudio: json['compressAudio'] as bool? ?? true,
      openAIApiKey: json['openAIApiKey'] as String?,
      aiModel: json['aiModel'] as String? ?? 'gpt-4o-mini',
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.7,
      maxTokens: (json['maxTokens'] as num?)?.toInt() ?? 2000,
      autoGeneratePRD: json['autoGeneratePRD'] as bool? ?? true,
      autoGenerateImplementationGuide:
          json['autoGenerateImplementationGuide'] as bool? ?? false,
      analyticsEnabled: json['analyticsEnabled'] as bool? ?? true,
      crashReportingEnabled: json['crashReportingEnabled'] as bool? ?? true,
      dataSharingEnabled: json['dataSharingEnabled'] as bool? ?? false,
      autoBackup: json['autoBackup'] as bool? ?? true,
      dataRetentionDays: (json['dataRetentionDays'] as num?)?.toInt() ?? 365,
      compactMode: json['compactMode'] as bool? ?? false,
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 1.0,
      showTutorials: json['showTutorials'] as bool? ?? true,
      quickActionsEnabled: json['quickActionsEnabled'] as bool? ?? true,
      autoSync: json['autoSync'] as bool? ?? true,
      syncOnWiFiOnly: json['syncOnWiFiOnly'] as bool? ?? false,
      syncFrequencyMinutes:
          (json['syncFrequencyMinutes'] as num?)?.toInt() ?? 30,
    );

Map<String, dynamic> _$UserPreferencesToJson(UserPreferences instance) =>
    <String, dynamic>{
      'themeMode': _$ThemeModeEnumMap[instance.themeMode]!,
      'language': instance.language,
      'notificationsEnabled': instance.notificationsEnabled,
      'soundEnabled': instance.soundEnabled,
      'vibrationEnabled': instance.vibrationEnabled,
      'audioQuality': _$AudioQualityEnumMap[instance.audioQuality]!,
      'autoSaveRecordings': instance.autoSaveRecordings,
      'backgroundRecording': instance.backgroundRecording,
      'maxRecordingDuration': instance.maxRecordingDuration,
      'autoUploadAudio': instance.autoUploadAudio,
      'autoDeleteOldFiles': instance.autoDeleteOldFiles,
      'compressAudio': instance.compressAudio,
      'openAIApiKey': instance.openAIApiKey,
      'aiModel': instance.aiModel,
      'temperature': instance.temperature,
      'maxTokens': instance.maxTokens,
      'autoGeneratePRD': instance.autoGeneratePRD,
      'autoGenerateImplementationGuide':
          instance.autoGenerateImplementationGuide,
      'analyticsEnabled': instance.analyticsEnabled,
      'crashReportingEnabled': instance.crashReportingEnabled,
      'dataSharingEnabled': instance.dataSharingEnabled,
      'autoBackup': instance.autoBackup,
      'dataRetentionDays': instance.dataRetentionDays,
      'compactMode': instance.compactMode,
      'fontSize': instance.fontSize,
      'showTutorials': instance.showTutorials,
      'quickActionsEnabled': instance.quickActionsEnabled,
      'autoSync': instance.autoSync,
      'syncOnWiFiOnly': instance.syncOnWiFiOnly,
      'syncFrequencyMinutes': instance.syncFrequencyMinutes,
    };

const _$ThemeModeEnumMap = {
  ThemeMode.system: 'system',
  ThemeMode.light: 'light',
  ThemeMode.dark: 'dark',
};

const _$AudioQualityEnumMap = {
  AudioQuality.low: 'low',
  AudioQuality.medium: 'medium',
  AudioQuality.high: 'high',
  AudioQuality.lossless: 'lossless',
};
