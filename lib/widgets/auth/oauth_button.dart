import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../constants/app_colors.dart';
import '../../screens/auth/welcome_screen.dart';

class OAuthButton extends StatelessWidget {
  final OAuthProvider provider;
  final VoidCallback onPressed;
  final bool isLoading;

  const OAuthButton({
    super.key,
    required this.provider,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _getBackgroundColor(),
          foregroundColor: _getForegroundColor(),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            side: BorderSide(
              color: _getBorderColor(),
              width: 1,
            ),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(_getForegroundColor()),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _getIcon(),
                  const SizedBox(width: AppConstants.defaultPadding),
                  Text(
                    _getButtonText(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (provider) {
      case OAuthProvider.apple:
        return Colors.black;
      case OAuthProvider.google:
        return AppColors.surface;
    }
  }

  Color _getForegroundColor() {
    switch (provider) {
      case OAuthProvider.apple:
        return Colors.white;
      case OAuthProvider.google:
        return AppColors.textPrimary;
    }
  }

  Color _getBorderColor() {
    switch (provider) {
      case OAuthProvider.apple:
        return Colors.black;
      case OAuthProvider.google:
        return AppColors.textHint;
    }
  }

  Widget _getIcon() {
    switch (provider) {
      case OAuthProvider.apple:
        return const Icon(
          Icons.apple,
          size: 24,
        );
      case OAuthProvider.google:
        // Use a built-in icon instead of an asset image
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: const Icon(
            Icons.g_mobiledata,
            size: 20,
            color: Colors.blue,
          ),
        );
    }
  }

  String _getButtonText() {
    switch (provider) {
      case OAuthProvider.apple:
        return 'Continue with Apple';
      case OAuthProvider.google:
        return 'Continue with Google';
    }
  }
}