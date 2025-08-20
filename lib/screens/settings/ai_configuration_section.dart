import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/settings/settings_components.dart';
import '../../services/openai_service.dart';

class AIConfigurationSection extends StatelessWidget {
  const AIConfigurationSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, SettingsProvider>(
      builder: (context, authProvider, settingsProvider, child) {
        final userId = authProvider.user?.id;
        if (userId == null) return const SizedBox();

        return SettingsSection(
          title: 'AI Configuration',
          description: 'Configure AI-powered features and content generation',
          children: [
            // OpenAI API Key
            SettingsTextTile(
              title: 'OpenAI API Key',
              subtitle: 'Your personal OpenAI API key for AI features',
              icon: Icons.key,
              value: settingsProvider.openAIApiKey != null 
                  ? '••••••••••••${settingsProvider.openAIApiKey!.substring(settingsProvider.openAIApiKey!.length - 4)}'
                  : null,
              placeholder: 'Enter your OpenAI API key',
              obscureText: true,
              onChanged: (value) {
                settingsProvider.updateOpenAIApiKey(userId, value.isEmpty ? null : value);
              },
            ),

            const SettingsDivider(),

            // AI Model Selection
            SettingsDropdownTile<String>(
              title: 'AI Model',
              subtitle: 'Choose the AI model for content generation',
              icon: Icons.psychology,
              value: settingsProvider.aiModel,
              items: _getAIModelItems(),
              onChanged: (value) {
                if (value != null) {
                  settingsProvider.updateAIModel(userId, value);
                }
              },
            ),

            const SettingsDivider(),

            // Temperature Setting
            SettingsSliderTile(
              title: 'Creativity Level',
              subtitle: 'Controls randomness in AI responses',
              icon: Icons.tune,
              value: settingsProvider.temperature,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              valueFormatter: (value) => _formatTemperature(value),
              onChanged: (value) {
                settingsProvider.updateTemperature(userId, value);
              },
            ),

            const SettingsDivider(),

            // Max Tokens
            SettingsSliderTile(
              title: 'Response Length',
              subtitle: 'Maximum length of AI-generated content',
              icon: Icons.text_fields,
              value: settingsProvider.maxTokens.toDouble(),
              min: 500,
              max: 4000,
              divisions: 7,
              valueFormatter: (value) => '${value.round()} tokens',
              onChanged: (value) {
                settingsProvider.updateMaxTokens(userId, value.round());
              },
            ),

            const SettingsDivider(),

            // Auto Generate PRD
            SettingsToggleTile(
              title: 'Auto Generate PRD',
              subtitle: 'Automatically create Product Requirements Document',
              icon: Icons.description,
              value: settingsProvider.autoGeneratePRD,
              onChanged: (value) {
                settingsProvider.updateAutoGeneratePRD(userId, value);
              },
            ),

            const SettingsDivider(),

            // Auto Generate Implementation Guide
            SettingsToggleTile(
              title: 'Auto Generate Implementation Guide',
              subtitle: 'Automatically create technical implementation guide',
              icon: Icons.code,
              value: settingsProvider.autoGenerateImplementationGuide,
              onChanged: (value) {
                settingsProvider.updateAutoGenerateImplementationGuide(userId, value);
              },
            ),

            const SettingsDivider(),

            // Test AI Connection
            SettingsNavigationTile(
              title: 'Test AI Connection',
              subtitle: 'Verify your AI configuration is working',
              icon: Icons.wifi_tethering,
              onTap: () => _testAIConnection(context),
            ),

            const SettingsDivider(),

            // AI Usage Statistics
            SettingsNavigationTile(
              title: 'AI Usage Statistics',
              subtitle: 'View your AI usage and costs',
              icon: Icons.analytics,
              onTap: () => _showAIUsageStats(context),
            ),

            const SettingsDivider(),

            // Advanced AI Settings
            SettingsNavigationTile(
              title: 'Advanced AI Settings',
              subtitle: 'Configure advanced AI parameters',
              icon: Icons.settings_applications,
              onTap: () => _showAdvancedAISettings(context),
            ),
          ],
        );
      },
    );
  }

  List<DropdownMenuItem<String>> _getAIModelItems() {
    final models = {
      'gpt-4o-mini': 'GPT-4o Mini (Recommended)',
      'gpt-4o': 'GPT-4o (Most Capable)',
      'gpt-4-turbo': 'GPT-4 Turbo (Fast & Capable)',
      'gpt-3.5-turbo': 'GPT-3.5 Turbo (Fast & Economical)',
    };

    return models.entries.map((entry) {
      return DropdownMenuItem<String>(
        value: entry.key,
        child: Text(entry.value),
      );
    }).toList();
  }

  String _formatTemperature(double value) {
    if (value <= 0.3) return 'Conservative';
    if (value <= 0.7) return 'Balanced';
    return 'Creative';
  }

  void _testAIConnection(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            const SizedBox(height: AppConstants.defaultPadding),
            Text('Testing AI connection...'),
          ],
        ),
      ),
    );

    try {
      // Test the OpenAI connection
      final openAIService = OpenAIService.instance;
      final testResponse = await openAIService.generateChatCompletion(
        prompt: 'Hello, this is a connection test. Please respond with "Connection successful".',
        maxTokens: 50,
      );

      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        
        if (testResponse.isNotEmpty) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: AppConstants.smallPadding),
                  Text('Connection Successful'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your AI configuration is working correctly!'),
                  const SizedBox(height: AppConstants.defaultPadding),
                  Container(
                    padding: const EdgeInsets.all(AppConstants.smallPadding),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                    ),
                    child: Text(
                      'Response: $testResponse',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Great!'),
                ),
              ],
            ),
          );
        } else {
          _showConnectionError(context, 'Empty response from AI service');
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        _showConnectionError(context, e.toString());
      }
    }
  }

  void _showConnectionError(BuildContext context, String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error, color: AppColors.error),
            const SizedBox(width: AppConstants.smallPadding),
            Text('Connection Failed'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('There was an issue with your AI configuration:'),
            const SizedBox(height: AppConstants.defaultPadding),
            Container(
              padding: const EdgeInsets.all(AppConstants.smallPadding),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
              child: Text(
                error,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            const Text(
              'Please check your API key and try again.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAIUsageStats(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('AI Usage Statistics'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.analytics,
              size: 64,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            const Text(
              'AI usage tracking and cost analysis will be available in a future update.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Container(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
              child: const Column(
                children: [
                  Text(
                    'Coming Soon:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AppConstants.smallPadding),
                  Text('• Token usage tracking'),
                  Text('• Cost estimation'),
                  Text('• Usage history'),
                  Text('• Monthly reports'),
                ],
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

  void _showAdvancedAISettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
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
                'Advanced AI Settings',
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
                          const ListTile(
                            leading: Icon(Icons.info, color: AppColors.info),
                            title: Text('System Prompts'),
                            subtitle: Text('Customize AI behavior and responses'),
                            trailing: Icon(Icons.chevron_right),
                          ),
                          const SettingsDivider(),
                          const ListTile(
                            leading: Icon(Icons.memory, color: AppColors.primary),
                            title: Text('Context Window'),
                            subtitle: Text('Adjust conversation memory length'),
                            trailing: Icon(Icons.chevron_right),
                          ),
                          const SettingsDivider(),
                          const ListTile(
                            leading: Icon(Icons.speed, color: AppColors.warning),
                            title: Text('Response Speed'),
                            subtitle: Text('Balance between speed and quality'),
                            trailing: Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.defaultPadding),
                    Card(
                      child: Column(
                        children: [
                          const ListTile(
                            leading: Icon(Icons.filter_list, color: AppColors.secondary),
                            title: Text('Content Filters'),
                            subtitle: Text('Configure content moderation'),
                            trailing: Icon(Icons.chevron_right),
                          ),
                          const SettingsDivider(),
                          const ListTile(
                            leading: Icon(Icons.language, color: AppColors.accent),
                            title: Text('Output Language'),
                            subtitle: Text('Preferred language for AI responses'),
                            trailing: Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.defaultPadding),
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppConstants.defaultPadding),
                        child: Column(
                          children: [
                            Icon(
                              Icons.construction,
                              size: 48,
                              color: AppColors.textHint,
                            ),
                            const SizedBox(height: AppConstants.smallPadding),
                            Text(
                              'Advanced AI settings are coming soon!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
