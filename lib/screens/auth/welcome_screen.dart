import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../utils/error_handler.dart';
import '../../widgets/auth/oauth_button.dart';
import '../../widgets/common/loading_overlay.dart';
import 'sign_in_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return LoadingOverlay(
            isLoading: authProvider.isLoading,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.largePadding),
                child: Column(
                  children: [
                    const Spacer(),
                    
                    // App Icon and Branding
                    _buildHeader(context),
                    
                    const SizedBox(height: AppConstants.largePadding * 2),
                    
                    // Voice Input Example
                    _buildVoiceExample(context),
                    
                    const Spacer(),
                    
                    // Authentication Options
                    _buildAuthOptions(context, authProvider),
                    
                    const SizedBox(height: AppConstants.defaultPadding),
                    
                    // Terms and Privacy
                    _buildTermsAndPrivacy(context),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        // App Icon
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.lightbulb_outline,
            size: 60,
            color: AppColors.primary,
          ),
        ),
        
        const SizedBox(height: AppConstants.largePadding),
        
        // App Name
        Text(
          AppConstants.appName,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        
        const SizedBox(height: AppConstants.smallPadding),
        
        // Tagline
        Text(
          'Transform ideas into reality',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.normal,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Description
        Text(
          'Voice-powered idea capture that transforms spoken thoughts into structured PRDs and implementation guides.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildVoiceExample(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mic,
              color: AppColors.textOnPrimary,
              size: 20,
            ),
          ),
          
          const SizedBox(width: AppConstants.defaultPadding),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Just speak, we\'ll handle the rest',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                
                const SizedBox(height: AppConstants.smallPadding),
                
                Text(
                  '"I want to build a mobile app for tracking expenses..."',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthOptions(BuildContext context, AuthProvider authProvider) {
    return Column(
      children: [
        // Apple Sign In
        OAuthButton(
          provider: OAuthProvider.apple,
          onPressed: () => _handleAppleSignIn(context, authProvider),
          isLoading: authProvider.isLoading,
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Google Sign In
        OAuthButton(
          provider: OAuthProvider.google,
          onPressed: () => _handleGoogleSignIn(context, authProvider),
          isLoading: authProvider.isLoading,
        ),
        
        const SizedBox(height: AppConstants.defaultPadding),
        
        // Email Sign In
        TextButton(
          onPressed: authProvider.isLoading 
              ? null 
              : () => _navigateToEmailSignIn(context),
          child: const Text('Continue with Email'),
        ),
      ],
    );
  }

  Widget _buildTermsAndPrivacy(BuildContext context) {
    return Column(
      children: [
        Text(
          'By continuing, you agree to our',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        
        const SizedBox(height: AppConstants.smallPadding),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () => _showTermsOfService(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Terms',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            
            Text(
              ' and ',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            
            TextButton(
              onPressed: () => _showPrivacyPolicy(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Privacy Policy',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _handleAppleSignIn(BuildContext context, AuthProvider authProvider) async {
    final success = await authProvider.signInWithApple();
    
    if (!success && authProvider.hasError) {
      if (context.mounted) {
        ErrorHandler.handleError(authProvider.error!, context: context);
      }
    }
  }

  Future<void> _handleGoogleSignIn(BuildContext context, AuthProvider authProvider) async {
    final success = await authProvider.signInWithGoogle();
    
    if (!success && authProvider.hasError) {
      if (context.mounted) {
        ErrorHandler.handleError(authProvider.error!, context: context);
      }
    }
  }

  void _navigateToEmailSignIn(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SignInScreen(),
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'Terms of Service content would go here. This would include the legal terms and conditions for using the Fekra app.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Privacy Policy content would go here. This would include information about how user data is collected, used, and protected.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

enum OAuthProvider {
  apple,
  google,
}