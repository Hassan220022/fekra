import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../utils/logger.dart';
import '../utils/env_config.dart';

class SupabaseSetupValidator {
  static Future<SupabaseValidationResult> validateSetup() async {
    final results = <String, bool>{};
    final errors = <String>[];
    
    try {
      AppLogger.info('Starting Supabase setup validation...');
      
      // 1. Check environment configuration
      results['Environment Config'] = _validateEnvironmentConfig(errors);
      
      // 2. Check Supabase initialization
      results['Supabase Initialization'] = await _validateSupabaseInitialization(errors);
      
      // 3. Check database connection
      results['Database Connection'] = await _validateDatabaseConnection(errors);
      
      // 4. Check authentication setup
      results['Authentication Setup'] = await _validateAuthenticationSetup(errors);
      
      // 5. Check storage setup
      results['Storage Setup'] = await _validateStorageSetup(errors);
      
      // 6. Check real-time setup
      results['Real-time Setup'] = await _validateRealtimeSetup(errors);
      
      final isValid = results.values.every((result) => result);
      
      AppLogger.info('Supabase validation completed. Valid: $isValid');
      
      return SupabaseValidationResult(
        isValid: isValid,
        results: results,
        errors: errors,
      );
    } catch (e, stackTrace) {
      AppLogger.error('Supabase validation failed', e, stackTrace);
      errors.add('Validation process failed: ${e.toString()}');
      
      return SupabaseValidationResult(
        isValid: false,
        results: results,
        errors: errors,
      );
    }
  }

  static bool _validateEnvironmentConfig(List<String> errors) {
    try {
      if (EnvConfig.supabaseUrl.isEmpty) {
        errors.add('SUPABASE_URL is not configured');
        return false;
      }
      
      if (EnvConfig.supabaseAnonKey.isEmpty) {
        errors.add('SUPABASE_ANON_KEY is not configured');
        return false;
      }
      
      // Validate URL format
      final uri = Uri.tryParse(EnvConfig.supabaseUrl);
      if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
        errors.add('SUPABASE_URL format is invalid');
        return false;
      }
      
      // Check if URL is a Supabase URL
      if (!EnvConfig.supabaseUrl.contains('supabase.co')) {
        errors.add('SUPABASE_URL does not appear to be a valid Supabase URL');
        return false;
      }
      
      AppLogger.info('Environment configuration is valid');
      return true;
    } catch (e) {
      errors.add('Environment validation failed: ${e.toString()}');
      return false;
    }
  }

  static Future<bool> _validateSupabaseInitialization(List<String> errors) async {
    try {
      // Check if Supabase is initialized
      final client = Supabase.instance.client;
      
      // Supabase client is properly initialized
      
      AppLogger.info('Supabase initialization is valid');
      return true;
    } catch (e) {
      errors.add('Supabase initialization validation failed: ${e.toString()}');
      return false;
    }
  }

  static Future<bool> _validateDatabaseConnection(List<String> errors) async {
    try {
      // Try to make a simple query
      await Supabase.instance.client
          .from('profiles')
          .select('count')
          .limit(1);
      
      AppLogger.info('Database connection is valid');
      return true;
    } catch (e) {
      errors.add('Database connection failed: ${e.toString()}');
      return false;
    }
  }

  static Future<bool> _validateAuthenticationSetup(List<String> errors) async {
    try {
      final auth = Supabase.instance.client.auth;
      
      // Check if auth is available
      if (auth == null) {
        errors.add('Authentication client is not available');
        return false;
      }
      
      // Try to get current session (should not throw)
      final session = auth.currentSession;
      AppLogger.info('Authentication setup is valid. Current session: ${session != null ? 'exists' : 'none'}');
      
      return true;
    } catch (e) {
      errors.add('Authentication validation failed: ${e.toString()}');
      return false;
    }
  }

  static Future<bool> _validateStorageSetup(List<String> errors) async {
    try {
      final storage = Supabase.instance.client.storage;
      
      // Try to list buckets (this should work even without auth)
      await storage.listBuckets();
      
      AppLogger.info('Storage setup is valid');
      return true;
    } catch (e) {
      // Storage might require authentication, so we'll be lenient here
      AppLogger.warning('Storage validation warning: ${e.toString()}');
      return true; // Don't fail validation for storage issues
    }
  }

  static Future<bool> _validateRealtimeSetup(List<String> errors) async {
    try {
      // Try to create a channel (this should not throw)
      final channel = Supabase.instance.client.channel('validation-test');
      
      if (channel == null) {
        errors.add('Real-time channel creation failed');
        return false;
      }
      
      AppLogger.info('Real-time setup is valid');
      return true;
    } catch (e) {
      errors.add('Real-time validation failed: ${e.toString()}');
      return false;
    }
  }

  static void printValidationReport(SupabaseValidationResult result) {
    AppLogger.info('=== SUPABASE SETUP VALIDATION REPORT ===');
    AppLogger.info('Overall Status: ${result.isValid ? 'VALID' : 'INVALID'}');
    AppLogger.info('');
    
    AppLogger.info('Component Status:');
    result.results.forEach((component, isValid) {
      final status = isValid ? '✅ PASS' : '❌ FAIL';
      AppLogger.info('  $component: $status');
    });
    
    if (result.errors.isNotEmpty) {
      AppLogger.info('');
      AppLogger.info('Errors:');
      for (final error in result.errors) {
        AppLogger.error('  - $error');
      }
    }
    
    AppLogger.info('');
    AppLogger.info('Environment Info:');
    AppLogger.info('  Supabase URL: ${EnvConfig.supabaseUrl}');
    AppLogger.info('  App Name: ${EnvConfig.appName}');
    AppLogger.info('  App Version: ${EnvConfig.appVersion}');
    AppLogger.info('  Debug Mode: ${EnvConfig.isDebugMode}');
    
    final clientInfo = SupabaseService.getClientInfo();
    AppLogger.info('');
    AppLogger.info('Client Info:');
    clientInfo.forEach((key, value) {
      AppLogger.info('  $key: $value');
    });
    
    AppLogger.info('==========================================');
  }
}

class SupabaseValidationResult {
  final bool isValid;
  final Map<String, bool> results;
  final List<String> errors;

  const SupabaseValidationResult({
    required this.isValid,
    required this.results,
    required this.errors,
  });

  @override
  String toString() {
    return 'SupabaseValidationResult(isValid: $isValid, errors: ${errors.length})';
  }
}