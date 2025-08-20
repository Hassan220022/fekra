import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../widgets/settings/settings_components.dart';

class AboutSection extends StatefulWidget {
  const AboutSection({super.key});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  void _loadPackageInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = packageInfo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'About',
      description: 'App information and support',
      children: [
        // App Info
        Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            children: [
              // App Icon and Name
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius * 2),
                ),
                child: const Icon(
                  Icons.lightbulb,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              
              Text(
                'Fekra',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppConstants.smallPadding),
              
              Text(
                'Voice Idea Capture',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppConstants.smallPadding),
              
              if (_packageInfo != null) ...[
                Text(
                  'Version ${_packageInfo!.version} (${_packageInfo!.buildNumber})',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ] else ...[
                const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
        ),

        const SettingsDivider(),

        // What's New
        SettingsNavigationTile(
          title: 'What\'s New',
          subtitle: 'See the latest features and improvements',
          icon: Icons.new_releases,
          onTap: () => _showWhatsNew(context),
        ),

        const SettingsDivider(),

        // Help & Support
        SettingsNavigationTile(
          title: 'Help & Support',
          subtitle: 'Get help and contact support',
          icon: Icons.help,
          onTap: () => _showHelpSupport(context),
        ),

        const SettingsDivider(),

        // Privacy Policy
        SettingsNavigationTile(
          title: 'Privacy Policy',
          subtitle: 'Read our privacy policy',
          icon: Icons.privacy_tip,
          onTap: () => _openPrivacyPolicy(),
        ),

        const SettingsDivider(),

        // Terms of Service
        SettingsNavigationTile(
          title: 'Terms of Service',
          subtitle: 'Read our terms of service',
          icon: Icons.gavel,
          onTap: () => _openTermsOfService(),
        ),

        const SettingsDivider(),

        // Rate the App
        SettingsNavigationTile(
          title: 'Rate the App',
          subtitle: 'Help us improve by rating the app',
          icon: Icons.star,
          onTap: () => _rateApp(),
        ),

        const SettingsDivider(),

        // Share the App
        SettingsNavigationTile(
          title: 'Share the App',
          subtitle: 'Tell your friends about Fekra',
          icon: Icons.share,
          onTap: () => _shareApp(),
        ),

        const SettingsDivider(),

        // Contact Us
        SettingsNavigationTile(
          title: 'Contact Us',
          subtitle: 'Get in touch with our team',
          icon: Icons.email,
          onTap: () => _contactUs(),
        ),

        const SettingsDivider(),

        // Open Source Licenses
        SettingsNavigationTile(
          title: 'Open Source Licenses',
          subtitle: 'View third-party licenses',
          icon: Icons.code,
          onTap: () => _showLicenses(context),
        ),
      ],
    );
  }

  void _showWhatsNew(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('What\'s New'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFeatureItem(
                '🎤 Enhanced Voice Recording',
                'Improved audio quality and background recording support',
              ),
              _buildFeatureItem(
                '🤖 AI-Powered Features',
                'Generate PRDs and implementation guides automatically',
              ),
              _buildFeatureItem(
                '🎨 Modern UI Design',
                'Refreshed interface with better accessibility',
              ),
              _buildFeatureItem(
                '⚙️ Comprehensive Settings',
                'Full control over app preferences and behavior',
              ),
              _buildFeatureItem(
                '☁️ Cloud Sync',
                'Seamless synchronization across all your devices',
              ),
              _buildFeatureItem(
                '🔒 Enhanced Security',
                'Improved data protection and privacy controls',
              ),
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

  Widget _buildFeatureItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpSupport(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Help & Support',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            
            ListTile(
              leading: const Icon(Icons.quiz, color: AppColors.primary),
              title: const Text('FAQ'),
              subtitle: const Text('Frequently asked questions'),
              onTap: () {
                Navigator.pop(context);
                _showFAQ(context);
              },
            ),
            
            ListTile(
              leading: const Icon(Icons.video_library, color: AppColors.secondary),
              title: const Text('Video Tutorials'),
              subtitle: const Text('Learn how to use Fekra'),
              onTap: () {
                Navigator.pop(context);
                _openVideoTutorials();
              },
            ),
            
            ListTile(
              leading: const Icon(Icons.bug_report, color: AppColors.warning),
              title: const Text('Report a Bug'),
              subtitle: const Text('Help us fix issues'),
              onTap: () {
                Navigator.pop(context);
                _reportBug();
              },
            ),
            
            ListTile(
              leading: const Icon(Icons.feedback, color: AppColors.accent),
              title: const Text('Send Feedback'),
              subtitle: const Text('Share your thoughts'),
              onTap: () {
                Navigator.pop(context);
                _sendFeedback();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFAQ(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Frequently Asked Questions'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFAQItem(
                'How do I record a voice idea?',
                'Tap the microphone button on the home screen and start speaking. The app will automatically transcribe your voice.',
              ),
              _buildFAQItem(
                'Can I use the app offline?',
                'You can record ideas offline, but transcription and AI features require an internet connection.',
              ),
              _buildFAQItem(
                'How do I organize my ideas?',
                'Use categories to organize your ideas. You can create custom categories or use the default ones.',
              ),
              _buildFAQItem(
                'Is my data secure?',
                'Yes, all your data is encrypted and stored securely. We follow industry best practices for data protection.',
              ),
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

  Widget _buildFAQItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  void _openPrivacyPolicy() async {
    const url = 'https://fekra.app/privacy';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _openTermsOfService() async {
    const url = 'https://fekra.app/terms';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _rateApp() async {
    // TODO: Implement app store rating
    // For now, show a placeholder
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('App store rating will be available soon'),
        backgroundColor: AppColors.info,
      ),
    );
  }

  void _shareApp() async {
    // TODO: Implement app sharing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('App sharing will be available soon'),
        backgroundColor: AppColors.info,
      ),
    );
  }

  void _contactUs() async {
    const email = 'support@fekra.app';
    final subject = 'Fekra App Support';
    final body = 'Hi Fekra team,\n\nI need help with...\n\nApp Version: ${_packageInfo?.version ?? 'Unknown'}\nDevice: ${Theme.of(context).platform.name}';
    
    final url = 'mailto:$email?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open email app. Please contact support@fekra.app'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _openVideoTutorials() async {
    const url = 'https://fekra.app/tutorials';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _reportBug() async {
    const email = 'bugs@fekra.app';
    final subject = 'Bug Report - Fekra App';
    final body = 'Bug Description:\n\nSteps to Reproduce:\n1. \n2. \n3. \n\nExpected Behavior:\n\nActual Behavior:\n\nApp Version: ${_packageInfo?.version ?? 'Unknown'}\nDevice: ${Theme.of(context).platform.name}';
    
    final url = 'mailto:$email?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _sendFeedback() async {
    const email = 'feedback@fekra.app';
    final subject = 'Feedback - Fekra App';
    final body = 'Hi Fekra team,\n\nI wanted to share some feedback about the app:\n\n\n\nApp Version: ${_packageInfo?.version ?? 'Unknown'}';
    
    final url = 'mailto:$email?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _showLicenses(BuildContext context) {
    showLicensePage(
      context: context,
      applicationName: 'Fekra',
      applicationVersion: _packageInfo?.version ?? 'Unknown',
      applicationIcon: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
        child: const Icon(
          Icons.lightbulb,
          size: 30,
          color: Colors.white,
        ),
      ),
    );
  }
}
