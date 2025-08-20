import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/settings/settings_components.dart';
import '../../utils/logger.dart';

class AuthenticationSettingsSection extends StatelessWidget {
  const AuthenticationSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Authentication & Security',
      description: 'Manage your account security and connected services',
      children: [
        // Connected Accounts
        SettingsNavigationTile(
          title: 'Connected Accounts',
          subtitle: 'Manage linked social accounts',
          icon: Icons.link,
          onTap: () => _showConnectedAccounts(context),
        ),
        
        const SettingsDivider(),
        
        // Change Password
        SettingsNavigationTile(
          title: 'Change Password',
          subtitle: 'Update your account password',
          icon: Icons.lock_outline,
          onTap: () => _showChangePassword(context),
        ),
        
        const SettingsDivider(),
        
        // Two-Factor Authentication
        SettingsNavigationTile(
          title: 'Two-Factor Authentication',
          subtitle: 'Add an extra layer of security',
          icon: Icons.security,
          onTap: () => _showTwoFactorAuth(context),
        ),
        
        const SettingsDivider(),
        
        // Active Sessions
        SettingsNavigationTile(
          title: 'Active Sessions',
          subtitle: 'Manage your active login sessions',
          icon: Icons.devices,
          onTap: () => _showActiveSessions(context),
        ),
        
        const SettingsDivider(),
        
        // Sign Out
        SettingsNavigationTile(
          title: 'Sign Out',
          subtitle: 'Sign out from this device',
          icon: Icons.logout,
          onTap: () => _showSignOutConfirmation(context),
        ),
        
        const SettingsDivider(),
        
        // Delete Account
        SettingsNavigationTile(
          title: 'Delete Account',
          subtitle: 'Permanently delete your account and data',
          icon: Icons.delete_forever,
          onTap: () => _showDeleteAccountConfirmation(context),
        ),
      ],
    );
  }

  void _showConnectedAccounts(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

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
                'Connected Accounts',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              
              // Connected Accounts List
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    _buildConnectedAccountTile(
                      context,
                      'Google',
                      Icons.g_mobiledata,
                      user.appMetadata['provider'] == 'google',
                      () => _connectGoogle(context),
                      () => _disconnectGoogle(context),
                    ),
                    _buildConnectedAccountTile(
                      context,
                      'Apple',
                      Icons.apple,
                      user.appMetadata['provider'] == 'apple',
                      () => _connectApple(context),
                      () => _disconnectApple(context),
                    ),
                    _buildConnectedAccountTile(
                      context,
                      'Email',
                      Icons.email,
                      user.appMetadata['provider'] == 'email',
                      null, // Cannot connect email separately
                      null, // Cannot disconnect primary email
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

  Widget _buildConnectedAccountTile(
    BuildContext context,
    String provider,
    IconData icon,
    bool isConnected,
    VoidCallback? onConnect,
    VoidCallback? onDisconnect,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(provider),
        subtitle: Text(isConnected ? 'Connected' : 'Not connected'),
        trailing: isConnected
            ? (onDisconnect != null
                ? TextButton(
                    onPressed: onDisconnect,
                    child: const Text('Disconnect'),
                  )
                : const Icon(Icons.check_circle, color: AppColors.success))
            : (onConnect != null
                ? TextButton(
                    onPressed: onConnect,
                    child: const Text('Connect'),
                  )
                : null),
      ),
    );
  }

  void _showChangePassword(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Change Password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                    prefixIcon: Icon(Icons.lock),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your current password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                TextFormField(
                  controller: newPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                TextFormField(
                  controller: confirmPasswordController,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value != newPasswordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (formKey.currentState!.validate()) {
                        setState(() => isLoading = true);
                        try {
                          await Supabase.instance.client.auth.updateUser(
                            UserAttributes(password: newPasswordController.text),
                          );
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Password updated successfully'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to update password: $e'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        } finally {
                          setState(() => isLoading = false);
                        }
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTwoFactorAuth(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Two-Factor Authentication'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.security,
              size: 64,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              'Two-factor authentication adds an extra layer of security to your account.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              'This feature will be available in a future update.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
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

  void _showActiveSessions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Active Sessions'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.phone_android),
              title: Text('Current Device'),
              subtitle: Text('Active now'),
              trailing: Icon(Icons.check_circle, color: AppColors.success),
            ),
            Text(
              'Session management features will be available in a future update.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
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

  void _showSignOutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await context.read<AuthProvider>().signOut();
                if (context.mounted) {
                  Navigator.pop(context);
                  // Navigation will be handled by AuthWrapper
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to sign out: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountConfirmation(BuildContext context) {
    final confirmController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This action cannot be undone. This will permanently delete your account and all associated data.',
              style: TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            const Text('Type "DELETE" to confirm:'),
            const SizedBox(height: AppConstants.smallPadding),
            TextFormField(
              controller: confirmController,
              decoration: const InputDecoration(
                hintText: 'DELETE',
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
              if (confirmController.text == 'DELETE') {
                // TODO: Implement account deletion
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Account deletion will be available in a future update'),
                    backgroundColor: AppColors.warning,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please type "DELETE" to confirm'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }

  void _connectGoogle(BuildContext context) {
    // TODO: Implement Google OAuth connection
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Google connection will be available in a future update'),
        backgroundColor: AppColors.info,
      ),
    );
  }

  void _disconnectGoogle(BuildContext context) {
    // TODO: Implement Google OAuth disconnection
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Google disconnection will be available in a future update'),
        backgroundColor: AppColors.info,
      ),
    );
  }

  void _connectApple(BuildContext context) {
    // TODO: Implement Apple Sign-In connection
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Apple connection will be available in a future update'),
        backgroundColor: AppColors.info,
      ),
    );
  }

  void _disconnectApple(BuildContext context) {
    // TODO: Implement Apple Sign-In disconnection
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Apple disconnection will be available in a future update'),
        backgroundColor: AppColors.info,
      ),
    );
  }
}
