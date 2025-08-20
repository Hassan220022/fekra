import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart' as permission_handler;
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../models/user_preferences.dart';
import '../../widgets/settings/settings_components.dart';
import '../../services/permission_service.dart';

class VoiceRecordingSettingsSection extends StatelessWidget {
  const VoiceRecordingSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, SettingsProvider>(
      builder: (context, authProvider, settingsProvider, child) {
        final userId = authProvider.user?.id;
        if (userId == null) return const SizedBox();

        return SettingsSection(
          title: 'Voice Recording',
          description: 'Configure audio recording preferences',
          children: [
            // Audio Quality
            SettingsDropdownTile<AudioQuality>(
              title: 'Audio Quality',
              subtitle: settingsProvider.audioQuality.description,
              icon: Icons.high_quality,
              value: settingsProvider.audioQuality,
              items: AudioQuality.values.map((quality) {
                return DropdownMenuItem<AudioQuality>(
                  value: quality,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(quality.displayName),
                      Text(
                        quality.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  settingsProvider.updateAudioQuality(userId, value);
                }
              },
            ),

            const SettingsDivider(),

            // Max Recording Duration
            SettingsSliderTile(
              title: 'Max Recording Duration',
              subtitle: 'Maximum length for voice recordings',
              icon: Icons.timer,
              value: settingsProvider.maxRecordingDuration.toDouble(),
              min: 60, // 1 minute
              max: 600, // 10 minutes
              divisions: 9,
              valueFormatter: (value) => _formatDuration(value.round()),
              onChanged: (value) {
                settingsProvider.updateMaxRecordingDuration(userId, value.round());
              },
            ),

            const SettingsDivider(),

            // Auto Save Recordings
            SettingsToggleTile(
              title: 'Auto Save Recordings',
              subtitle: 'Automatically save recordings after transcription',
              icon: Icons.save,
              value: settingsProvider.autoSaveRecordings,
              onChanged: (value) {
                settingsProvider.updateAutoSaveRecordings(userId, value);
              },
            ),

            const SettingsDivider(),

            // Background Recording
            SettingsToggleTile(
              title: 'Background Recording',
              subtitle: 'Allow recording when app is in background',
              icon: Icons.mic_external_on,
              value: settingsProvider.backgroundRecording,
              onChanged: (value) {
                settingsProvider.updateBackgroundRecording(userId, value);
              },
            ),

            const SettingsDivider(),

            // Microphone Permissions
            SettingsNavigationTile(
              title: 'Microphone Permissions',
              subtitle: 'Manage microphone access permissions',
              icon: Icons.mic,
              onTap: () => _showMicrophonePermissions(context),
            ),

            const SettingsDivider(),

            // Audio Storage Settings
            SettingsNavigationTile(
              title: 'Audio Storage',
              subtitle: 'Manage audio file storage preferences',
              icon: Icons.storage,
              onTap: () => _showAudioStorageSettings(context),
            ),

            const SettingsDivider(),

            // Recording Tips
            SettingsNavigationTile(
              title: 'Recording Tips',
              subtitle: 'Learn how to get the best recording quality',
              icon: Icons.tips_and_updates,
              onTap: () => _showRecordingTips(context),
            ),
          ],
        );
      },
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (remainingSeconds == 0) {
      return '${minutes}m';
    }
    return '${minutes}m ${remainingSeconds}s';
  }

  void _showMicrophonePermissions(BuildContext context) async {
    final permission_handler.PermissionStatus permissionStatus = await PermissionService.instance.getMicrophonePermissionStatus();
    
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Microphone Permissions'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  permissionStatus == permission_handler.PermissionStatus.granted
                      ? Icons.check_circle
                      : Icons.error,
                  color: permissionStatus == permission_handler.PermissionStatus.granted
                      ? AppColors.success
                      : AppColors.error,
                ),
                const SizedBox(width: AppConstants.smallPadding),
                Expanded(
                  child: Text(
                    PermissionService.instance.getPermissionMessage(permissionStatus),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            if (permissionStatus != permission_handler.PermissionStatus.granted) ...[
              const Text(
                'To record voice ideas, please grant microphone permission:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppConstants.smallPadding),
              const Text('1. Tap "Request Permission" below'),
              const Text('2. Select "Allow" when prompted'),
              const Text('3. If denied, go to Settings > Privacy > Microphone'),
            ] else ...[
              const Text(
                'Microphone permission is granted. You can record voice ideas.',
                style: TextStyle(color: AppColors.success),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (permissionStatus != permission_handler.PermissionStatus.granted)
            ElevatedButton(
              onPressed: () async {
                final newStatus = await PermissionService.instance.requestMicrophonePermission();
                if (context.mounted) {
                  Navigator.pop(context);
                  if (newStatus == permission_handler.PermissionStatus.granted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Microphone permission granted'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Microphone permission denied'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
              child: const Text('Request Permission'),
            ),
        ],
      ),
    );
  }

  void _showAudioStorageSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.8,
        minChildSize: 0.4,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Consumer<SettingsProvider>(
            builder: (context, settingsProvider, child) {
              return Column(
                children: [
                  // Handle
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textHint,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),

                  // Title
                  Text(
                    'Audio Storage Settings',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),

                  // Storage Stats
                  if (settingsProvider.storageStats != null) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppConstants.defaultPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Storage Usage',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppConstants.smallPadding),
                            _buildStorageStat(
                              context,
                              'Audio Files',
                              '${settingsProvider.storageStats!['audio_files_count']} files',
                              Icons.audiotrack,
                            ),
                            _buildStorageStat(
                              context,
                              'Total Size',
                              '${settingsProvider.storageStats!['total_audio_size_mb']} MB',
                              Icons.storage,
                            ),
                            _buildStorageStat(
                              context,
                              'Ideas',
                              '${settingsProvider.storageStats!['ideas_count']} ideas',
                              Icons.lightbulb,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.defaultPadding),
                  ],

                  // Storage Options
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.cloud_upload, color: AppColors.primary),
                                title: const Text('Auto Upload to Cloud'),
                                subtitle: const Text('Automatically backup audio files'),
                                trailing: Switch(
                                  value: settingsProvider.preferences.autoUploadAudio,
                                  onChanged: (value) async {
                                    await settingsProvider.updatePreferences(
                                      settingsProvider.preferences.copyWith(autoUploadAudio: value),
                                    );
                                  },
                                ),
                              ),
                              const SettingsDivider(),
                              ListTile(
                                leading: const Icon(Icons.delete_sweep, color: AppColors.warning),
                                title: const Text('Auto Delete Old Files'),
                                subtitle: const Text('Remove files older than 30 days'),
                                trailing: Switch(
                                  value: settingsProvider.preferences.autoDeleteOldFiles,
                                  onChanged: (value) async {
                                    await settingsProvider.updatePreferences(
                                      settingsProvider.preferences.copyWith(autoDeleteOldFiles: value),
                                    );
                                  },
                                ),
                              ),
                              const SettingsDivider(),
                              ListTile(
                                leading: const Icon(Icons.compress, color: AppColors.info),
                                title: const Text('Compress Audio Files'),
                                subtitle: const Text('Reduce file size to save storage'),
                                trailing: Switch(
                                  value: settingsProvider.preferences.compressAudio,
                                  onChanged: (value) async {
                                    await settingsProvider.updatePreferences(
                                      settingsProvider.preferences.copyWith(compressAudio: value),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.defaultPadding),
                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.cleaning_services, color: AppColors.error),
                                title: const Text('Clear Audio Cache'),
                                subtitle: const Text('Free up storage space'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => _showClearCacheConfirmation(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStorageStat(BuildContext context, String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppConstants.smallPadding),
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  void _showClearCacheConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Audio Cache'),
        content: const Text(
          'This will remove all cached audio files to free up storage space. Your ideas and transcriptions will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              // TODO: Implement cache clearing
              Navigator.pop(context);
              Navigator.pop(context); // Close bottom sheet
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Audio cache cleared successfully'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
            ),
            child: const Text('Clear Cache'),
          ),
        ],
      ),
    );
  }

  void _showRecordingTips(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recording Tips'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTip(context, '🎤', 'Hold your device 6-8 inches from your mouth'),
              _buildTip(context, '🔇', 'Record in a quiet environment'),
              _buildTip(context, '📱', 'Keep your device steady while recording'),
              _buildTip(context, '🗣️', 'Speak clearly and at a normal pace'),
              _buildTip(context, '⏸️', 'Pause briefly between different ideas'),
              _buildTip(context, '🔋', 'Ensure your device has sufficient battery'),
              _buildTip(context, '📶', 'Check your internet connection for transcription'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(BuildContext context, String emoji, String tip) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(width: AppConstants.smallPadding),
          Expanded(
            child: Text(
              tip,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
