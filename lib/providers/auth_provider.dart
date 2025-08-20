import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../services/app_lifecycle_service.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';

enum AuthEvent { signedIn, signedOut, tokenRefreshed, userUpdated }

enum AuthStatus { initial, authenticated, unauthenticated }

class AuthState {
  final AuthEvent event;
  final AuthStatus status;
  final Session? session;
  
  const AuthState({required this.event, required this.status, this.session});
  
  // Static constants for common states
  static const AuthState initial = AuthState(event: AuthEvent.signedOut, status: AuthStatus.initial);
  static const AuthState authenticated = AuthState(event: AuthEvent.signedIn, status: AuthStatus.authenticated);
  static const AuthState unauthenticated = AuthState(event: AuthEvent.signedOut, status: AuthStatus.unauthenticated);
}

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final SessionService _sessionService = SessionService.instance;
  final AppLifecycleService _lifecycleService = AppLifecycleService.instance;
  
  AuthProvider(this._authService) {
    _init();
  }

  // State
  User? _user;
  bool _isLoading = false;
  AppError? _error;
  AuthState _authState = AuthState.initial;

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  AppError? get error => _error;
  AuthState get authState => _authState;
  bool get isAuthenticated => _user != null;
  bool get hasError => _error != null;

  void _init() {
    // Initialize session service
    _sessionService.initialize();
    
    // Initialize app lifecycle service
    _lifecycleService.initialize(onSessionExpired: _handleSessionExpired);
    
    // Set initial user if already authenticated
    _user = _authService.currentUser;
    _authState = _user != null 
        ? AuthState(event: AuthEvent.signedIn, status: AuthStatus.authenticated)
        : AuthState(event: AuthEvent.signedOut, status: AuthStatus.unauthenticated);
    
    // Check session validity on init
    if (_user != null && _sessionService.isSessionExpired() && _sessionService.isAutoSignOutEnabled()) {
      AppLogger.info('Session expired on init, signing out');
      signOut();
    }
    
    // Notify listeners about initial state
    notifyListeners();
    
    // Listen to auth state changes
    _authService.authStateChanges.listen((authState) {
      _handleAuthStateChange(authState);
    });
  }

  void _handleAuthStateChange(supabase.AuthState supabaseAuthState) {
    AppLogger.info('Auth state changed: ${supabaseAuthState.event}');
    
    switch (supabaseAuthState.event) {
      case AuthChangeEvent.initialSession:
        _user = supabaseAuthState.session?.user;
        _authState = _user != null 
            ? AuthState(event: AuthEvent.signedIn, status: AuthStatus.authenticated, session: supabaseAuthState.session)
            : AuthState(event: AuthEvent.signedOut, status: AuthStatus.unauthenticated);
        _error = null;
        if (_user != null) {
          _sessionService.updateLastActiveTime();
        }
        break;
      case AuthChangeEvent.signedIn:
        _user = supabaseAuthState.session?.user;
        _authState = AuthState(event: AuthEvent.signedIn, status: AuthStatus.authenticated, session: supabaseAuthState.session);
        _error = null;
        // Update session on successful sign in
        _sessionService.updateLastActiveTime();
        break;
      case AuthChangeEvent.signedOut:
        _user = null;
        _authState = AuthState(event: AuthEvent.signedOut, status: AuthStatus.unauthenticated);
        _error = null;
        // Clear session data on sign out
        _sessionService.clearSession();
        break;
      case AuthChangeEvent.userUpdated:
        _user = supabaseAuthState.session?.user;
        _authState = _user != null 
            ? AuthState(event: AuthEvent.userUpdated, status: AuthStatus.authenticated, session: supabaseAuthState.session)
            : AuthState(event: AuthEvent.signedOut, status: AuthStatus.unauthenticated);
        // Update session on user update
        _sessionService.updateLastActiveTime();
        break;
      case AuthChangeEvent.passwordRecovery:
        // Handle password recovery if needed
        break;
      case AuthChangeEvent.tokenRefreshed:
        _user = supabaseAuthState.session?.user;
        _authState = _user != null 
            ? AuthState(event: AuthEvent.tokenRefreshed, status: AuthStatus.authenticated, session: supabaseAuthState.session)
            : AuthState(event: AuthEvent.signedOut, status: AuthStatus.unauthenticated);
        // Update session on token refresh
        _sessionService.updateLastActiveTime();
        break;
      default:
        break;
    }
    
    notifyListeners();
  }

  void _handleSessionExpired() {
    AppLogger.info('Session expired, signing out user');
    signOut();
  }

  // Sign in with Apple
  Future<bool> signInWithApple() async {
    return await _performAuthAction(() => _authService.signInWithApple());
  }

  // Sign in with Google
  Future<bool> signInWithGoogle() async {
    return await _performAuthAction(() => _authService.signInWithGoogle());
  }

  // Sign in with email and password
  Future<bool> signInWithEmailPassword(String email, String password) async {
    return await _performAuthAction(
      () => _authService.signInWithEmailPassword(email, password),
    );
  }

  // Sign up with email and password
  Future<bool> signUpWithEmailPassword(
    String email, 
    String password, 
    {Map<String, dynamic>? userData}
  ) async {
    return await _performAuthAction(
      () => _authService.signUpWithEmailPassword(email, password, userData: userData),
    );
  }

  // Sign out
  Future<void> signOut() async {
    _setLoading(true);
    _clearError();
    
    try {
      await _authService.signOut();
      AppLogger.info('User signed out successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Sign out failed', e, stackTrace);
      _setError(AppError.authentication(
        message: 'Sign out failed',
        details: e.toString(),
      ));
    } finally {
      _setLoading(false);
    }
  }

  // Reset password
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();
    
    try {
      await _authService.resetPassword(email);
      AppLogger.info('Password reset email sent');
      return true;
    } catch (e, stackTrace) {
      AppLogger.error('Password reset failed', e, stackTrace);
      _setError(AppError.authentication(
        message: 'Password reset failed',
        details: e.toString(),
      ));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Generic auth action performer
  Future<bool> _performAuthAction(Future<AuthResult> Function() action) async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await action();
      
      if (result.isSuccess) {
        AppLogger.info('Authentication action successful');
        return true;
      } else {
        _setError(result.error!);
        return false;
      }
    } catch (e, stackTrace) {
      AppLogger.error('Authentication action failed', e, stackTrace);
      _setError(AppError.authentication(
        message: 'Authentication failed',
        details: e.toString(),
      ));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  void _setError(AppError error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  void clearError() {
    _clearError();
  }

  // Session management methods
  bool get isSessionValid => _lifecycleService.isSessionValid();
  
  Map<String, dynamic> get sessionInfo => _lifecycleService.getSessionInfo();
  
  void updateActivity() {
    _lifecycleService.updateActivity();
  }

  Future<void> setAutoSignOutEnabled(bool enabled) async {
    await _sessionService.setAutoSignOutEnabled(enabled);
    notifyListeners();
  }

  bool get isAutoSignOutEnabled => _sessionService.isAutoSignOutEnabled();

  @override
  void dispose() {
    _lifecycleService.dispose();
    super.dispose();
  }
}

