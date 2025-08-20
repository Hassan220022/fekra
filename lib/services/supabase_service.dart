import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logging/logging.dart';
import '../utils/env_config.dart';
import '../utils/logger.dart';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();
  static bool _isInitialized = false;
  
  SupabaseService._();

  SupabaseClient get client => Supabase.instance.client;
  GoTrueClient get auth => client.auth;
  
  static Future<void> initialize() async {
    try {
      AppLogger.info('Initializing Supabase...');
      
      // Check if already initialized
      if (_isInitialized) {
        AppLogger.info('Supabase already initialized, skipping...');
        return;
      }
      
      // Validate environment configuration first
      EnvConfig.validateConfig();
      
      try {
        await Supabase.initialize(
          url: EnvConfig.supabaseUrl,
          anonKey: EnvConfig.supabaseAnonKey,
          authOptions: const FlutterAuthClientOptions(
            authFlowType: AuthFlowType.pkce,
          ),
          realtimeClientOptions: const RealtimeClientOptions(
            logLevel: RealtimeLogLevel.info,
          ),
          storageOptions: const StorageClientOptions(
            retryAttempts: 10,
          ),
          // Enable debug mode in development
          debug: EnvConfig.isDebugMode,
        );
      } catch (e) {
        if (e.toString().contains('already initialized')) {
          AppLogger.info('Supabase was already initialized, continuing...');
          _isInitialized = true;
          return;
        } else {
          rethrow;
        }
      }
      
      AppLogger.info('Supabase initialized successfully');
      _isInitialized = true;
      
      // Set up global Supabase logging if needed
      _setupSupabaseLogging();
      
      // Validate the setup
      await _validateSetup();
      
    } catch (e, stackTrace) {
      AppLogger.error('Failed to initialize Supabase', e, stackTrace);
      rethrow;
    }
  }

  static void _setupSupabaseLogging() {
    // Only enable detailed logging in debug mode
    if (EnvConfig.isDebugMode) {
      try {
        // Enable hierarchical logging
        hierarchicalLoggingEnabled = true;
        
        final supabaseLogger = Logger('supabase');
        supabaseLogger.level = Level.INFO; // Adjust as needed
        supabaseLogger.onRecord.listen((record) {
          AppLogger.info('Supabase: ${record.level.name}: ${record.message}');
        });
      } catch (e) {
        // Ignore logging setup errors
        AppLogger.info('Supabase logging setup skipped: $e');
      }
    }
  }

  // Get current user
  User? get currentUser => auth.currentUser;
  
  // Get current session
  Session? get currentSession => auth.currentSession;
  
  // Check if user is authenticated
  bool get isAuthenticated => currentUser != null;
  
  // Auth state stream
  Stream<AuthState> get authStateChanges => auth.onAuthStateChange;
  
  // Sign out
  Future<void> signOut() async {
    try {
      AppLogger.info('Signing out user');
      await auth.signOut();
      AppLogger.info('User signed out successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to sign out', e, stackTrace);
      rethrow;
    }
  }
  
  // Refresh session
  Future<AuthResponse> refreshSession() async {
    try {
      AppLogger.info('Refreshing session');
      final response = await auth.refreshSession();
      AppLogger.info('Session refreshed successfully');
      return response;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to refresh session', e, stackTrace);
      rethrow;
    }
  }
  
  // Get user profile data
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      if (!isAuthenticated) return null;
      
      final response = await client
          .from('profiles')
          .select()
          .eq('id', currentUser!.id)
          .maybeSingle();
      
      return response;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to get user profile', e, stackTrace);
      return null;
    }
  }
  
  // Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    try {
      if (!isAuthenticated) throw Exception('User not authenticated');
      
      await client
          .from('profiles')
          .upsert({
            'id': currentUser!.id,
            'updated_at': DateTime.now().toIso8601String(),
            ...data,
          });
      
      AppLogger.info('User profile updated successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to update user profile', e, stackTrace);
      rethrow;
    }
  }

  // Validate Supabase setup during initialization
  static Future<void> _validateSetup() async {
    try {
      AppLogger.info('Validating Supabase setup...');
      
      // Test database connection
      await Supabase.instance.client
          .from('profiles')
          .select('count')
          .limit(1);
      
      // Test storage access
      try {
        await Supabase.instance.client.storage.listBuckets();
      } catch (e) {
        AppLogger.warning('Storage validation warning (may require auth): $e');
      }
      
      // Test auth client
      final auth = Supabase.instance.client.auth;
      final currentSession = auth.currentSession;
      AppLogger.info('Auth client available. Current session: ${currentSession != null ? 'exists' : 'none'}');
      
      AppLogger.info('Supabase setup validation completed successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Supabase setup validation failed', e, stackTrace);
      // Don't rethrow here as this is just validation
    }
  }

  // Validate Supabase connection
  static Future<bool> validateConnection() async {
    try {
      AppLogger.info('Validating Supabase connection...');
      
      // Try to make a simple query to test connection
      await Supabase.instance.client
          .from('profiles')
          .select('count')
          .limit(1);
      
      AppLogger.info('Supabase connection validated successfully');
      return true;
    } catch (e, stackTrace) {
      AppLogger.error('Supabase connection validation failed', e, stackTrace);
      return false;
    }
  }

  // Get Supabase client info
  static Map<String, dynamic> getClientInfo() {
    final client = Supabase.instance.client;
    return {
      'supabaseUrl': EnvConfig.supabaseUrl,
      'hasAuth': client.auth != null,
      'hasStorage': client.storage != null,
      'isInitialized': true,
    };
  }
}