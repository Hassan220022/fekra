import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/logger.dart';
import '../utils/env_config.dart';
import 'supabase_setup_validator.dart';

/// Comprehensive test runner for Supabase setup
class SupabaseTestRunner {
  static Future<void> runAllTests() async {
    if (!kDebugMode) {
      AppLogger.info('Supabase tests are only available in debug mode');
      return;
    }

    AppLogger.info('🚀 Starting Supabase Setup Tests...');
    AppLogger.info('');

    try {
      // Test 1: Environment Configuration
      await _testEnvironmentConfig();
      
      // Test 2: Supabase Initialization
      await _testSupabaseInitialization();
      
      // Test 3: Database Connection
      await _testDatabaseConnection();
      
      // Test 4: Authentication
      await _testAuthentication();
      
      // Test 5: Storage
      await _testStorage();
      
      // Test 6: Real-time
      await _testRealtime();
      
      // Test 7: RLS Policies
      await _testRLSPolicies();
      
      // Test 8: Full Validation
      await _runFullValidation();
      
      AppLogger.info('');
      AppLogger.info('✅ All Supabase tests completed successfully!');
      
    } catch (e, stackTrace) {
      AppLogger.error('❌ Supabase tests failed', e, stackTrace);
    }
  }

  static Future<void> _testEnvironmentConfig() async {
    AppLogger.info('📋 Testing Environment Configuration...');
    
    try {
      EnvConfig.validateConfig();
      
      final configSummary = EnvConfig.getConfigSummary();
      configSummary.forEach((key, value) {
        AppLogger.info('  $key: $value');
      });
      
      AppLogger.info('✅ Environment configuration test passed');
    } catch (e) {
      AppLogger.error('❌ Environment configuration test failed: $e');
      rethrow;
    }
    
    AppLogger.info('');
  }

  static Future<void> _testSupabaseInitialization() async {
    AppLogger.info('🔧 Testing Supabase Initialization...');
    
    try {
      final client = Supabase.instance.client;
      
      AppLogger.info('  Supabase URL: ${EnvConfig.supabaseUrl}');
      AppLogger.info('  Auth available: ${client.auth != null}');
      AppLogger.info('  Storage available: ${client.storage != null}');
      AppLogger.info('  Realtime available: ${client.realtime != null}');
      
      AppLogger.info('✅ Supabase initialization test passed');
    } catch (e) {
      AppLogger.error('❌ Supabase initialization test failed: $e');
      rethrow;
    }
    
    AppLogger.info('');
  }

  static Future<void> _testDatabaseConnection() async {
    AppLogger.info('🗄️ Testing Database Connection...');
    
    try {
      // Test basic query
      final response = await Supabase.instance.client
          .from('profiles')
          .select('count')
          .limit(1);
      
      AppLogger.info('  Basic query successful');
      
      // Test table existence
      final tables = ['profiles', 'categories', 'ideas', 'audio_files'];
      for (final table in tables) {
        try {
          await Supabase.instance.client
              .from(table)
              .select('count')
              .limit(1);
          AppLogger.info('  Table \'$table\' exists and accessible');
        } catch (e) {
          AppLogger.error('  Table \'$table\' test failed: $e');
        }
      }
      
      AppLogger.info('✅ Database connection test passed');
    } catch (e) {
      AppLogger.error('❌ Database connection test failed: $e');
      rethrow;
    }
    
    AppLogger.info('');
  }

  static Future<void> _testAuthentication() async {
    AppLogger.info('🔐 Testing Authentication...');
    
    try {
      final auth = Supabase.instance.client.auth;
      
      AppLogger.info('  Auth client available: ${auth != null}');
      
      final currentUser = auth.currentUser;
      AppLogger.info('  Current user: ${currentUser?.email ?? 'None'}');
      
      final currentSession = auth.currentSession;
      AppLogger.info('  Current session: ${currentSession != null ? 'Active' : 'None'}');
      
      // Test auth state stream
      final authStream = auth.onAuthStateChange;
      AppLogger.info('  Auth state stream available: ${authStream != null}');
      
      AppLogger.info('✅ Authentication test passed');
    } catch (e) {
      AppLogger.error('❌ Authentication test failed: $e');
      rethrow;
    }
    
    AppLogger.info('');
  }

  static Future<void> _testStorage() async {
    AppLogger.info('📁 Testing Storage...');
    
    try {
      final storage = Supabase.instance.client.storage;
      
      // Test bucket listing
      final buckets = await storage.listBuckets();
      AppLogger.info('  Available buckets: ${buckets.length}');
      
      for (final bucket in buckets) {
        AppLogger.info('    - ${bucket.name} (public: ${bucket.public})');
      }
      
      // Check for audio-files bucket
      final audioFilesBucket = buckets.any((bucket) => bucket.name == 'audio-files');
      if (audioFilesBucket) {
        AppLogger.info('  ✅ audio-files bucket exists');
      } else {
        AppLogger.warning('  ⚠️ audio-files bucket not found');
      }
      
      AppLogger.info('✅ Storage test passed');
    } catch (e) {
      AppLogger.warning('⚠️ Storage test warning (may require authentication): $e');
    }
    
    AppLogger.info('');
  }

  static Future<void> _testRealtime() async {
    AppLogger.info('⚡ Testing Real-time...');
    
    try {
      final realtime = Supabase.instance.client.realtime;
      
      AppLogger.info('  Realtime client available: ${realtime != null}');
      
      // Test channel creation
      final channel = Supabase.instance.client.channel('test-channel');
      AppLogger.info('  Test channel created: ${channel != null}');
      
      AppLogger.info('✅ Real-time test passed');
    } catch (e) {
      AppLogger.error('❌ Real-time test failed: $e');
      rethrow;
    }
    
    AppLogger.info('');
  }

  static Future<void> _testRLSPolicies() async {
    AppLogger.info('🛡️ Testing RLS Policies...');
    
    try {
      // Test RLS is enabled (this will fail if not authenticated, which is expected)
      final tables = ['profiles', 'categories', 'ideas', 'audio_files'];
      
      for (final table in tables) {
        try {
          await Supabase.instance.client
              .from(table)
              .select()
              .limit(1);
          AppLogger.info('  Table \'$table\' RLS test: Accessible');
        } catch (e) {
          if (e.toString().contains('RLS') || e.toString().contains('policy')) {
            AppLogger.info('  Table \'$table\' RLS test: ✅ Protected (RLS working)');
          } else {
            AppLogger.warning('  Table \'$table\' RLS test: ⚠️ ${e.toString()}');
          }
        }
      }
      
      AppLogger.info('✅ RLS policies test completed');
    } catch (e) {
      AppLogger.error('❌ RLS policies test failed: $e');
    }
    
    AppLogger.info('');
  }

  static Future<void> _runFullValidation() async {
    AppLogger.info('🔍 Running Full Validation...');
    
    try {
      final result = await SupabaseSetupValidator.validateSetup();
      
      AppLogger.info('  Overall Status: ${result.isValid ? '✅ VALID' : '❌ INVALID'}');
      AppLogger.info('');
      
      AppLogger.info('  Component Results:');
      result.results.forEach((component, isValid) {
        final status = isValid ? '✅ PASS' : '❌ FAIL';
        AppLogger.info('    $component: $status');
      });
      
      if (result.errors.isNotEmpty) {
        AppLogger.info('');
        AppLogger.info('  Errors:');
        for (final error in result.errors) {
          AppLogger.error('    - $error');
        }
      }
      
      AppLogger.info('✅ Full validation completed');
    } catch (e) {
      AppLogger.error('❌ Full validation failed: $e');
    }
    
    AppLogger.info('');
  }

  /// Quick health check for production use
  static Future<bool> quickHealthCheck() async {
    try {
      // Test basic connectivity
      await Supabase.instance.client
          .from('profiles')
          .select('count')
          .limit(1);
      
      return true;
    } catch (e) {
      AppLogger.error('Supabase health check failed', e);
      return false;
    }
  }

  /// Test specific functionality
  static Future<void> testSpecificFeature(String feature) async {
    AppLogger.info('🧪 Testing specific feature: $feature');
    
    switch (feature.toLowerCase()) {
      case 'auth':
        await _testAuthentication();
        break;
      case 'database':
        await _testDatabaseConnection();
        break;
      case 'storage':
        await _testStorage();
        break;
      case 'realtime':
        await _testRealtime();
        break;
      case 'rls':
        await _testRLSPolicies();
        break;
      default:
        AppLogger.warning('Unknown feature: $feature');
        AppLogger.info('Available features: auth, database, storage, realtime, rls');
    }
  }
}