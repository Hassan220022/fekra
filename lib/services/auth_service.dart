import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';
import '../utils/env_config.dart';
import 'supabase_service.dart';

abstract class AuthService {
  Future<AuthResult> signInWithApple();
  Future<AuthResult> signInWithGoogle();
  Future<AuthResult> signInWithEmailPassword(String email, String password);
  Future<AuthResult> signUpWithEmailPassword(String email, String password, {Map<String, dynamic>? userData});
  Future<void> signOut();
  Future<void> resetPassword(String email);
  Stream<AuthState> get authStateChanges;
  User? get currentUser;
  bool get isAuthenticated;
}

class AuthResult {
  final bool isSuccess;
  final User? user;
  final Session? session;
  final AppError? error;

  const AuthResult({
    required this.isSuccess,
    this.user,
    this.session,
    this.error,
  });

  factory AuthResult.success(User user, Session session) {
    return AuthResult(
      isSuccess: true,
      user: user,
      session: session,
    );
  }

  factory AuthResult.successWithoutSession(User user) {
    return AuthResult(
      isSuccess: true,
      user: user,
      session: null,
    );
  }

  factory AuthResult.failure(AppError error) {
    return AuthResult(
      isSuccess: false,
      error: error,
    );
  }
}

class AuthServiceImpl implements AuthService {
  final SupabaseService _supabaseService = SupabaseService.instance;
  
  @override
  Stream<AuthState> get authStateChanges => _supabaseService.authStateChanges;
  
  @override
  User? get currentUser => _supabaseService.currentUser;
  
  @override
  bool get isAuthenticated => _supabaseService.isAuthenticated;

  @override
  Future<AuthResult> signInWithApple() async {
    try {
      AppLogger.info('Starting Apple sign-in');
      
      // Generate nonce for security
      final rawNonce = _generateNonce();
      final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

      // Request Apple ID credential
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      final idToken = credential.identityToken;
      if (idToken == null) {
        throw const AuthException('Could not find ID Token from Apple credential');
      }

      // Sign in with Supabase using Apple ID token
      final response = await _supabaseService.auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: idToken,
        nonce: rawNonce,
      );

      if (response.user != null && response.session != null) {
        AppLogger.info('Apple sign-in successful');
        
        // Create or update user profile
        await _createOrUpdateProfile(response.user!, {
          'full_name': _getFullNameFromAppleCredential(credential),
          'avatar_url': null,
          'provider': 'apple',
        });
        
        return AuthResult.success(response.user!, response.session!);
      } else {
        throw const AuthException('Apple sign-in failed');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Apple sign-in failed', e, stackTrace);
      return AuthResult.failure(
        AppError.authentication(
          message: 'Apple sign-in failed',
          details: e.toString(),
        ),
      );
    }
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    try {
      AppLogger.info('Starting Google sign-in');
      
      // Configure Google Sign-In with environment variables
      final webClientId = EnvConfig.googleWebClientId;
      final iosClientId = EnvConfig.googleIosClientId;
      
      if (!EnvConfig.isOAuthConfigured) {
        throw AppError.authentication(
          message: 'Google OAuth not configured',
          details: 'Please configure GOOGLE_WEB_CLIENT_ID and GOOGLE_IOS_CLIENT_ID in your .env file',
        );
      }

      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: iosClientId,
        serverClientId: webClientId,
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException('Google sign-in was cancelled');
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (accessToken == null || idToken == null) {
        throw const AuthException('Could not get Google tokens');
      }

      // Sign in with Supabase using Google ID token
      // Note: Google Sign-In doesn't use nonce the same way as Apple
      final response = await _supabaseService.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      if (response.user != null && response.session != null) {
        AppLogger.info('Google sign-in successful');
        
        // Create or update user profile
        await _createOrUpdateProfile(response.user!, {
          'full_name': googleUser.displayName,
          'avatar_url': googleUser.photoUrl,
          'provider': 'google',
        });
        
        return AuthResult.success(response.user!, response.session!);
      } else {
        throw const AuthException('Google sign-in failed');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Google sign-in failed', e, stackTrace);
      return AuthResult.failure(
        AppError.authentication(
          message: 'Google sign-in failed',
          details: e.toString(),
        ),
      );
    }
  }

  @override
  Future<AuthResult> signInWithEmailPassword(String email, String password) async {
    try {
      AppLogger.info('Starting email/password sign-in');
      
      final response = await _supabaseService.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null && response.session != null) {
        AppLogger.info('Email/password sign-in successful');
        return AuthResult.success(response.user!, response.session!);
      } else {
        throw const AuthException('Email/password sign-in failed');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Email/password sign-in failed', e, stackTrace);
      return AuthResult.failure(
        AppError.authentication(
          message: 'Sign-in failed',
          details: e.toString(),
        ),
      );
    }
  }

  @override
  Future<AuthResult> signUpWithEmailPassword(
    String email, 
    String password, 
    {Map<String, dynamic>? userData}
  ) async {
    try {
      AppLogger.info('Starting email/password sign-up');
      
      final response = await _supabaseService.auth.signUp(
        email: email,
        password: password,
        data: userData,
      );

      if (response.user != null) {
        AppLogger.info('Email/password sign-up successful');
        
        // Create user profile if session exists
        if (response.session != null) {
          await _createOrUpdateProfile(response.user!, {
            'full_name': userData?['full_name'],
            'provider': 'email',
            ...?userData,
          });
          
          return AuthResult.success(response.user!, response.session!);
        } else {
          // Email confirmation required - session will be null until email is confirmed
          return AuthResult.successWithoutSession(response.user!);
        }
      } else {
        throw const AuthException('Email/password sign-up failed');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Email/password sign-up failed', e, stackTrace);
      return AuthResult.failure(
        AppError.authentication(
          message: 'Sign-up failed',
          details: e.toString(),
        ),
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      AppLogger.info('Signing out user');
      await _supabaseService.signOut();
    } catch (e, stackTrace) {
      AppLogger.error('Sign-out failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      AppLogger.info('Sending password reset email');
      await _supabaseService.auth.resetPasswordForEmail(email);
      AppLogger.info('Password reset email sent successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Password reset failed', e, stackTrace);
      rethrow;
    }
  }

  // Helper methods
  String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String? _getFullNameFromAppleCredential(AuthorizationCredentialAppleID credential) {
    final givenName = credential.givenName;
    final familyName = credential.familyName;
    
    if (givenName != null && familyName != null) {
      return '$givenName $familyName';
    } else if (givenName != null) {
      return givenName;
    } else if (familyName != null) {
      return familyName;
    }
    
    return null;
  }

  Future<void> _createOrUpdateProfile(User user, Map<String, dynamic> data) async {
    try {
      await _supabaseService.updateUserProfile({
        'email': user.email,
        'updated_at': DateTime.now().toIso8601String(),
        ...data,
      });
    } catch (e, stackTrace) {
      AppLogger.error('Failed to create/update user profile', e, stackTrace);
      // Don't throw here as authentication was successful
    }
  }
}