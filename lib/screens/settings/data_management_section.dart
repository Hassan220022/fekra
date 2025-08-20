import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/settings/settings_components.dart';
import '../../utils/logger.dart';

class DataManagementSection extends StatelessWidget {
  const DataManagementSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, SettingsProvider>(
      builder: (context, authProvider, settingsProvider, child) {
        final userId = authProvider.user?.id;
        if (userId == null) return const SizedBox();

        return SettingsSection(
          title: 'Data Management',
          description: 'Manage your data, privacy, and backup settings',
          children: [
            // Export Data
            SettingsNavigationTile(
              title: 'Export Data',
              subtitle: 'Download all your ideas and data',
              icon: Icons.download,
              onTap: () => _exportData(context, userId),
            ),

            const SettingsDivider(),

            // Auto Backup
            SettingsToggleTile(
              title: 'Auto Backup',
              subtitle: 'Automatically backup your data to cloud',
              icon: Icons.backup,
              value: settingsProvider.autoBackup,
              onChanged: (value) {
                settingsProvider.updateAutoBackup(userId, value);
              },
            ),

            const SettingsDivider(),

            // Clear Cache
            SettingsNavigationTile(
              title: 'Clear Cache',
              subtitle: 'Free up storage space by clearing cache',
              icon: Icons.cleaning_services,
              onTap: () => _clearCache(context, userId),
            ),

            const SettingsDivider(),

            // Privacy Controls
            SettingsNavigationTile(
              title: 'Privacy Controls',
              subtitle: 'Manage data sharing and analytics',
              icon: Icons.privacy_tip,
              onTap: () => _showPrivacyControls(context),
            ),

            const SettingsDivider(),

            // Data Usage
            SettingsNavigationTile(
              title: 'Data Usage',
              subtitle: 'View storage usage and statistics',
              icon: Icons.storage,
              onTap: () => _showDataUsage(context),
            ),

            const SettingsDivider(),

            // Import Data
            SettingsNavigationTile(
              title: 'Import Data',
              subtitle: 'Restore data from backup file',
              icon: Icons.upload,
              onTap: () => _importData(context),
            ),
          ],
        );
      },
    );
  }

  void _exportData(BuildContext context, String userId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            const SizedBox(height: AppConstants.defaultPadding),
            Text('Exporting your data...'),
          ],
        ),
      ),
    );

    try {
      final settingsProvider = context.read<SettingsProvider>();
      final exportData = await settingsProvider.exportUserData(userId);
      
      // Create JSON file
      final jsonString = const JsonEncoder.withIndent('  ').convert(exportData);
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/fekra_export_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(jsonString);

      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        
        // Show export success dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.success),
                const SizedBox(width: AppConstants.smallPadding),
                Text('Export Successful'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your data has been exported successfully!'),
                const SizedBox(height: AppConstants.defaultPadding),
                Text(
                  'File: ${file.path.split('/').last}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await Share.shareXFiles([XFile(file.path)]);
                },
                child: const Text('Share'),
              ),
            ],
          ),
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to export data', e, stackTrace);
      
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export data: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _clearCache(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text(
          'This will clear all cached data including temporary files and images. Your ideas and settings will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              try {
                final settingsProvider = context.read<SettingsProvider>();
                await settingsProvider.clearUserCache(userId);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cache cleared successfully'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to clear cache: ${e.toString()}'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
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

  void _showPrivacyControls(BuildContext context) {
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
                    'Privacy Controls',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),

                  // Privacy Settings
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        Card(
                          child: Column(
                            children: [
                              SettingsToggleTile(
                                title: 'Analytics',
                                subtitle: 'Help improve the app with usage analytics',
                                icon: Icons.analytics,
                                value: settingsProvider.analyticsEnabled,
                                onChanged: (value) {
                                  settingsProvider.updateAnalyticsEnabled(userId, value);
                                },
                              ),
                              const SettingsDivider(),
                              SettingsToggleTile(
                                title: 'Crash Reporting',
                                subtitle: 'Send crash reports to help fix bugs',
                                icon: Icons.bug_report,
                                value: settingsProvider.crashReportingEnabled,
                                onChanged: (value) {
                                  settingsProvider.updateCrashReportingEnabled(userId, value);
                                },
                              ),
                              const SettingsDivider(),
                              SettingsToggleTile(
                                title: 'Data Sharing',
                                subtitle: 'Share anonymized data for research',
                                icon: Icons.share,
                                value: settingsProvider.dataSharingEnabled,
                                onChanged: (value) {
                                  settingsProvider.updateDataSharingEnabled(userId, value);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.defaultPadding),
                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.policy, color: AppColors.primary),
                                title: const Text('Privacy Policy'),
                                subtitle: const Text('Read our privacy policy'),
                                trailing: const Icon(Icons.open_in_new),
                                onTap: () {
                                  // TODO: Open privacy policy
                                },
                              ),
                              const SettingsDivider(),
                              ListTile(
                                leading: const Icon(Icons.gavel, color: AppColors.secondary),
                                title: const Text('Terms of Service'),
                                subtitle: const Text('Read our terms of service'),
                                trailing: const Icon(Icons.open_in_new),
                                onTap: () {
                                  // TODO: Open terms of service
                                },
                              ),
                              const SettingsDivider(),
                              ListTile(
                                leading: const Icon(Icons.contact_support, color: AppColors.accent),
                                title: const Text('Data Request'),
                                subtitle: const Text('Request your personal data'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => _showDataRequestDialog(context),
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

  void _showDataUsage(BuildContext context) {
    final settingsProvider = context.read<SettingsProvider>();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Data Usage'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (settingsProvider.storageStats != null) ...[
                _buildUsageStat(
                  context,
                  'Ideas',
                  '${settingsProvider.storageStats!['ideas_count']}',
                  Icons.lightbulb,
                ),
                _buildUsageStat(
                  context,
                  'Categories',
                  '${settingsProvider.storageStats!['categories_count']}',
                  Icons.category,
                ),
                _buildUsageStat(
                  context,
                  'Audio Files',
                  '${settingsProvider.storageStats!['audio_files_count']}',
                  Icons.audiotrack,
                ),
                _buildUsageStat(
                  context,
                  'Storage Used',
                  '${settingsProvider.storageStats!['total_audio_size_mb']} MB',
                  Icons.storage,
                ),
              ] else ...[
                const CircularProgressIndicator(),
                const SizedBox(height: AppConstants.defaultPadding),
                const Text('Loading usage statistics...'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageStat(BuildContext context, String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: AppConstants.defaultPadding),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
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

  void _importData(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Data'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.upload,
              size: 64,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              'Data import functionality will be available in a future update.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              'You will be able to restore your data from exported backup files.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDataRequestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Data Request'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You can request the following data:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text('• All your ideas and transcriptions'),
            Text('• Categories and organization data'),
            Text('• Audio files and recordings'),
            Text('• Account and profile information'),
            Text('• App usage and preferences'),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              'Data will be provided in JSON format within 30 days.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data request submitted. You will receive an email confirmation.'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Request Data'),
          ),
        ],
      ),
    );
  }
}
