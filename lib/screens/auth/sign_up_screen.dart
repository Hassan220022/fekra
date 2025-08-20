import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../utils/error_handler.dart';
import '../../utils/validators.dart';
import '../../widgets/common/loading_overlay.dart';
import 'sign_in_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return LoadingOverlay(
            isLoading: authProvider.isLoading,
            loadingText: 'Creating your account...',
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.largePadding),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppConstants.largePadding),
                      
                      // Header
                      _buildHeader(context),
                      
                      const SizedBox(height: AppConstants.largePadding * 2),
                      
                      // Name Fields
                      Row(
                        children: [
                          Expanded(child: _buildFirstNameField()),
                          const SizedBox(width: AppConstants.defaultPadding),
                          Expanded(child: _buildLastNameField()),
                        ],
                      ),
                      
                      const SizedBox(height: AppConstants.defaultPadding),
                      
                      // Email Field
                      _buildEmailField(),
                      
                      const SizedBox(height: AppConstants.defaultPadding),
                      
                      // Password Field
                      _buildPasswordField(),
                      
                      const SizedBox(height: AppConstants.largePadding),
                      
                      // Sign Up Button
                      _buildSignUpButton(context, authProvider),
                      
                      const SizedBox(height: AppConstants.largePadding),
                      
                      // Sign In Link
                      _buildSignInLink(context),
                    ],
                  ),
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
        Text(
          'Create Account',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        
        const SizedBox(height: AppConstants.smallPadding),
        
        Text(
          'Fill in your details to get started',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFirstNameField() {
    return TextFormField(
      controller: _firstNameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      validator: (value) => Validators.validateRequired(value, 'First name'),
      decoration: const InputDecoration(
        labelText: 'First Name',
        hintText: 'John',
        prefixIcon: Icon(Icons.person_outlined),
      ),
    );
  }

  Widget _buildLastNameField() {
    return TextFormField(
      controller: _lastNameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      validator: (value) => Validators.validateRequired(value, 'Last name'),
      decoration: const InputDecoration(
        labelText: 'Last Name',
        hintText: 'Doe',
        prefixIcon: Icon(Icons.person_outlined),
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      validator: Validators.validateEmail,
      decoration: const InputDecoration(
        labelText: 'Email Address',
        hintText: 'john.doe@example.com',
        prefixIcon: Icon(Icons.email_outlined),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.done,
      validator: Validators.validatePassword,
      decoration: InputDecoration(
        labelText: 'Password',
        hintText: 'Create a strong password',
        prefixIcon: const Icon(Icons.lock_outlined),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility : Icons.visibility_off,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        helperText: 'At least 8 characters with uppercase, lowercase, and number',
        helperMaxLines: 2,
      ),
      onFieldSubmitted: (_) => _handleSignUp(context),
    );
  }

  Widget _buildSignUpButton(BuildContext context, AuthProvider authProvider) {
    return ElevatedButton(
      onPressed: authProvider.isLoading 
          ? null 
          : () => _handleSignUp(context),
      child: const Text('Create Account'),
    );
  }

  Widget _buildSignInLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: () => _navigateToSignIn(context),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Sign In'),
        ),
      ],
    );
  }

  Future<void> _handleSignUp(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    
    final userData = {
      'full_name': '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}',
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
    };
    
    final success = await authProvider.signUpWithEmailPassword(
      _emailController.text.trim(),
      _passwordController.text,
      userData: userData,
    );

    if (success) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created successfully! Please check your email to verify your account.'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 5),
          ),
        );
        
        // Navigate back to sign in
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const SignInScreen(),
          ),
        );
      }
    } else if (authProvider.hasError) {
      if (context.mounted) {
        ErrorHandler.handleError(authProvider.error!, context: context);
      }
    }
  }

  void _navigateToSignIn(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const SignInScreen(),
      ),
    );
  }
}