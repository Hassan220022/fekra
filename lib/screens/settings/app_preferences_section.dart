import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../models/user_preferences.dart';
import '../../widgets/settings/settings_components.dart';

class AppPreferencesSection extends StatelessWidget {
  const AppPreferencesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, SettingsProvider>(
      builder: (context, authProvider, settingsProvider, child) {
        final userId = authProvider.user?.id;
        if (userId == null) return const SizedBox();

        return SettingsSection(
          title: 'App Preferences',
          description: 'Customize your app experience',
          children: [
            // Theme Selection
            SettingsDropdownTile<ThemeMode>(
              title: 'Theme',
              subtitle: 'Choose your preferred theme',
              icon: Icons.palette,
              value: settingsProvider.themeMode,
              items: ThemeMode.values.map((mode) {
                return DropdownMenuItem<ThemeMode>(
                  value: mode,
                  child: Text(mode.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  settingsProvider.updateThemeMode(userId, value);
                }
              },
            ),

            const SettingsDivider(),

            // Language Selection
            SettingsDropdownTile<String>(
              title: 'Language',
              subtitle: 'Select your preferred language',
              icon: Icons.language,
              value: settingsProvider.language,
              items: _getLanguageItems(),
              onChanged: (value) {
                if (value != null) {
                  settingsProvider.updateLanguage(userId, value);
                }
              },
            ),

            const SettingsDivider(),

            // Font Size
            SettingsSliderTile(
              title: 'Font Size',
              subtitle: 'Adjust text size for better readability',
              icon: Icons.text_fields,
              value: settingsProvider.fontSize,
              min: 0.8,
              max: 1.4,
              divisions: 6,
              valueFormatter: (value) => '${(value * 100).round()}%',
              onChanged: (value) {
                settingsProvider.updateFontSize(userId, value);
              },
            ),

            const SettingsDivider(),

            // Compact Mode
            SettingsToggleTile(
              title: 'Compact Mode',
              subtitle: 'Use smaller spacing and elements',
              icon: Icons.compress,
              value: settingsProvider.compactMode,
              onChanged: (value) {
                settingsProvider.updateCompactMode(userId, value);
              },
            ),

            const SettingsDivider(),

            // Notifications
            SettingsToggleTile(
              title: 'Notifications',
              subtitle: 'Receive app notifications',
              icon: Icons.notifications,
              value: settingsProvider.notificationsEnabled,
              onChanged: (value) {
                settingsProvider.updateNotificationsEnabled(userId, value);
              },
            ),

            const SettingsDivider(),

            // Sound Effects
            SettingsToggleTile(
              title: 'Sound Effects',
              subtitle: 'Play sounds for app interactions',
              icon: Icons.volume_up,
              value: settingsProvider.soundEnabled,
              onChanged: (value) {
                settingsProvider.updateSoundEnabled(userId, value);
              },
            ),

            const SettingsDivider(),

            // Vibration
            SettingsToggleTile(
              title: 'Vibration',
              subtitle: 'Vibrate for notifications and feedback',
              icon: Icons.vibration,
              value: settingsProvider.vibrationEnabled,
              onChanged: (value) {
                settingsProvider.updateVibrationEnabled(userId, value);
              },
            ),

            const SettingsDivider(),

            // Quick Actions
            SettingsToggleTile(
              title: 'Quick Actions',
              subtitle: 'Enable quick action shortcuts',
              icon: Icons.flash_on,
              value: settingsProvider.quickActionsEnabled,
              onChanged: (value) {
                settingsProvider.updateQuickActionsEnabled(userId, value);
              },
            ),

            const SettingsDivider(),

            // Show Tutorials
            SettingsToggleTile(
              title: 'Show Tutorials',
              subtitle: 'Display helpful tips and tutorials',
              icon: Icons.help_outline,
              value: settingsProvider.showTutorials,
              onChanged: (value) {
                settingsProvider.updateShowTutorials(userId, value);
              },
            ),

            const SettingsDivider(),

            // Advanced Settings
            SettingsNavigationTile(
              title: 'Advanced Settings',
              subtitle: 'Configure advanced app behavior',
              icon: Icons.settings_applications,
              onTap: () => _showAdvancedSettings(context),
            ),
          ],
        );
      },
    );
  }

  List<DropdownMenuItem<String>> _getLanguageItems() {
    final languages = {
      'en': 'English',
      'ar': 'العربية',
      'es': 'Español',
      'fr': 'Français',
      'de': 'Deutsch',
      'it': 'Italiano',
      'pt': 'Português',
      'ru': 'Русский',
      'zh': '中文',
      'ja': '日本語',
      'ko': '한국어',
    };

    return languages.entries.map((entry) {
      return DropdownMenuItem<String>(
        value: entry.key,
        child: Text(entry.value),
      );
    }).toList();
  }

  void _showAdvancedSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Consumer2<AuthProvider, SettingsProvider>(
            builder: (context, authProvider, settingsProvider, child) {
              final userId = authProvider.user?.id;
              if (userId == null) return const SizedBox();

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
                    'Advanced Settings',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),

                  // Advanced Settings List
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        Card(
                          child: Column(
                            children: [
                              // Auto Sync
                              SettingsToggleTile(
                                title: 'Auto Sync',
                                subtitle: 'Automatically sync data in background',
                                icon: Icons.sync,
                                value: settingsProvider.preferences.autoSync,
                                onChanged: (value) async {
                                  await settingsProvider.updatePreferences(
                                    settingsProvider.preferences.copyWith(autoSync: value),
                                  );
                                },
                              ),

                              const SettingsDivider(),

                              // Sync on WiFi Only
                              SettingsToggleTile(
                                title: 'Sync on WiFi Only',
                                subtitle: 'Only sync when connected to WiFi',
                                icon: Icons.wifi,
                                value: settingsProvider.preferences.syncOnWiFiOnly,
                                enabled: settingsProvider.preferences.autoSync,
                                onChanged: (value) async {
                                  await settingsProvider.updatePreferences(
                                    settingsProvider.preferences.copyWith(syncOnWiFiOnly: value),
                                  );
                                },
                              ),

                              const SettingsDivider(),

                              // Sync Frequency
                              SettingsDropdownTile<int>(
                                title: 'Sync Frequency',
                                subtitle: 'How often to sync data',
                                icon: Icons.schedule,
                                value: settingsProvider.preferences.syncFrequencyMinutes,
                                enabled: settingsProvider.preferences.autoSync,
                                items: [
                                  const DropdownMenuItem(value: 15, child: Text('Every 15 minutes')),
                                  const DropdownMenuItem(value: 30, child: Text('Every 30 minutes')),
                                  const DropdownMenuItem(value: 60, child: Text('Every hour')),
                                  const DropdownMenuItem(value: 180, child: Text('Every 3 hours')),
                                  const DropdownMenuItem(value: 360, child: Text('Every 6 hours')),
                                ],
                                onChanged: (value) async {
                                  if (value != null) {
                                    await settingsProvider.updatePreferences(
                                      settingsProvider.preferences.copyWith(syncFrequencyMinutes: value),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppConstants.defaultPadding),

                        Card(
                          child: Column(
                            children: [
                              // Data Retention
                              SettingsDropdownTile<int>(
                                title: 'Data Retention',
                                subtitle: 'How long to keep deleted items',
                                icon: Icons.delete_sweep,
                                value: settingsProvider.preferences.dataRetentionDays,
                                items: [
                                  const DropdownMenuItem(value: 30, child: Text('30 days')),
                                  const DropdownMenuItem(value: 90, child: Text('90 days')),
                                  const DropdownMenuItem(value: 180, child: Text('6 months')),
                                  const DropdownMenuItem(value: 365, child: Text('1 year')),
                                  const DropdownMenuItem(value: -1, child: Text('Forever')),
                                ],
                                onChanged: (value) async {
                                  if (value != null) {
                                    await settingsProvider.updatePreferences(
                                      settingsProvider.preferences.copyWith(dataRetentionDays: value),
                                    );
                                  }
                                },
                              ),

                              const SettingsDivider(),

                              // Reset Settings
                              SettingsNavigationTile(
                                title: 'Reset Settings',
                                subtitle: 'Reset all settings to defaults',
                                icon: Icons.restore,
                                onTap: () => _showResetConfirmation(context, userId),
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

  void _showResetConfirmation(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await context.read<SettingsProvider>().resetToDefaults(userId);
                if (context.mounted) {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Close bottom sheet
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Settings reset to defaults'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to reset settings: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
