import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/openai_service.dart';
import '../utils/logger.dart';
import '../utils/env_config.dart';
import 'backend_validation_runner.dart';

/// Manual backend testing utility for development
class ManualBackendTest {
  /// Run a quick backend health check
  static Future<void> quickHealthCheck() async {
    if (!kDebugMode) return;
    
    AppLogger.info('🏥 Running Quick Backend Health Check...');
    AppLogger.info('-' * 40);
    
    try {
      // 1. Environment Check
      AppLogger.info('📋 Environment: ${EnvConfig.isConfigured ? '✅' : '❌'}');
      
      // 2. Supabase Connection
      final connectionTest = await _testSupabaseConnection();
      AppLogger.info('🔧 Supabase: ${connectionTest ? '✅' : '❌'}');
      
      // 3. Database Tables
      final tablesTest = await _testDatabaseTables();
      AppLogger.info('🗄️ Database: ${tablesTest ? '✅' : '❌'}');
      
      // 4. OpenAI Connection
      final openAITest = await _testOpenAI();
      AppLogger.info('🤖 OpenAI: ${openAITest ? '✅' : '❌'}');
      
      // 5. OAuth Configuration
      final oauthTest = EnvConfig.isOAuthConfigured;
      AppLogger.info('🔑 OAuth: ${oauthTest ? '✅' : '⚠️'}');
      
      AppLogger.info('-' * 40);
      
      final allGood = connectionTest && tablesTest && openAITest;
      if (allGood) {
        AppLogger.info('🎉 Backend Health: EXCELLENT - Ready for development!');
      } else {
        AppLogger.warning('⚠️ Backend Health: ISSUES DETECTED - Check logs above');
      }
      
    } catch (e, stackTrace) {
      AppLogger.error('❌ Health check failed', e, stackTrace);
    }
  }

  /// Test specific backend component
  static Future<void> testComponent(String component) async {
    if (!kDebugMode) return;
    
    AppLogger.info('🧪 Testing Component: $component');
    
    switch (component.toLowerCase()) {
      case 'supabase':
        await _testSupabaseConnection();
        break;
      case 'database':
        await _testDatabaseTables();
        break;
      case 'openai':
        await _testOpenAI();
        break;
      case 'oauth':
        await _testOAuth();
        break;
      case 'storage':
        await _testStorage();
        break;
      case 'auth':
        await _testAuthentication();
        break;
      default:
        AppLogger.warning('Unknown component: $component');
        AppLogger.info('Available: supabase, database, openai, oauth, storage, auth');
    }
  }

  /// Run full validation (wrapper for BackendValidationRunner)
  static Future<void> runFullValidation() async {
    if (!kDebugMode) return;
    
    final result = await BackendValidationRunner.runFullValidation();
    BackendValidationRunner.printValidationReport(result);
  }

  // Private test methods
  static Future<bool> _testSupabaseConnection() async {
    try {
      await Supabase.instance.client.from('profiles').select('count').limit(1);
      AppLogger.info('  ✅ Supabase connection successful');
      return true;
    } catch (e) {
      AppLogger.error('  ❌ Supabase connection failed: $e');
      return false;
    }
  }

  static Future<bool> _testDatabaseTables() async {
    try {
      final tables = ['profiles', 'categories', 'ideas', 'audio_files'];
      int successCount = 0;
      
      for (final table in tables) {
        try {
          await Supabase.instance.client.from(table).select('count').limit(1);
          AppLogger.info('    ✅ Table \'$table\' accessible');
          successCount++;
        } catch (e) {
          AppLogger.warning('    ⚠️ Table \'$table\' issue: $e');
        }
      }
      
      final success = successCount == tables.length;
      AppLogger.info('  📊 Database tables: $successCount/${tables.length} accessible');
      return success;
    } catch (e) {
      AppLogger.error('  ❌ Database test failed: $e');
      return false;
    }
  }

  static Future<bool> _testOpenAI() async {
    try {
      final openAI = OpenAIService.instance;
      final isValid = await openAI.validateApiKey();
      
      if (isValid) {
        AppLogger.info('  ✅ OpenAI API key valid');
        
        // Test model availability
        final models = await openAI.getAvailableModels();
        AppLogger.info('  📋 Available models: ${models.length}');
        
        return true;
      } else {
        AppLogger.error('  ❌ OpenAI API key invalid');
        return false;
      }
    } catch (e) {
      AppLogger.error('  ❌ OpenAI test failed: $e');
      return false;
    }
  }

  static Future<void> _testOAuth() async {
    try {
      final isConfigured = EnvConfig.isOAuthConfigured;
      
      if (isConfigured) {
        AppLogger.info('  ✅ OAuth configuration complete');
        AppLogger.info('    Google Web Client ID: ${EnvConfig.googleWebClientId.substring(0, 20)}...');
        AppLogger.info('    Google iOS Client ID: ${EnvConfig.googleIosClientId.substring(0, 20)}...');
        AppLogger.info('    Apple Service ID: ${EnvConfig.appleServiceId}');
      } else {
        AppLogger.warning('  ⚠️ OAuth configuration incomplete');
      }
    } catch (e) {
      AppLogger.error('  ❌ OAuth test failed: $e');
    }
  }

  static Future<void> _testStorage() async {
    try {
      final storage = Supabase.instance.client.storage;
      final buckets = await storage.listBuckets();
      
      AppLogger.info('  📁 Storage buckets: ${buckets.length}');
      
      final audioFilesBucket = buckets.any((bucket) => bucket.name == 'audio-files');
      if (audioFilesBucket) {
        AppLogger.info('    ✅ audio-files bucket exists');
      } else {
        AppLogger.warning('    ⚠️ audio-files bucket missing');
      }
    } catch (e) {
      AppLogger.warning('  ⚠️ Storage test warning (may require auth): $e');
    }
  }

  static Future<void> _testAuthentication() async {
    try {
      final auth = Supabase.instance.client.auth;
      
      AppLogger.info('  🔐 Auth client: ${auth != null ? '✅' : '❌'}');
      
      final currentUser = auth.currentUser;
      final currentSession = auth.currentSession;
      
      AppLogger.info('  👤 Current user: ${currentUser?.email ?? 'None'}');
      AppLogger.info('  🎫 Current session: ${currentSession != null ? 'Active' : 'None'}');
      
      // Test auth state stream
      final authStream = auth.onAuthStateChange;
      AppLogger.info('  📡 Auth state stream: ${authStream != null ? '✅' : '❌'}');
      
    } catch (e) {
      AppLogger.error('  ❌ Authentication test failed: $e');
    }
  }

  /// Create test data (for development only)
  static Future<void> createTestData() async {
    if (!kDebugMode) {
      AppLogger.warning('Test data creation is only available in debug mode');
      return;
    }
    
    AppLogger.info('🧪 Creating test data...');
    AppLogger.warning('⚠️ This requires authentication - make sure you\'re signed in');
    
    try {
      // This would require authentication, so we'll just log what would be created
      AppLogger.info('Test data that would be created:');
      AppLogger.info('  📝 Sample categories (Mobile App, Web App, AI/ML)');
      AppLogger.info('  💡 Sample ideas with transcripts');
      AppLogger.info('  📄 Sample PRDs and implementation guides');
      AppLogger.info('');
      AppLogger.info('To create actual test data, implement authentication first');
      
    } catch (e) {
      AppLogger.error('❌ Test data creation failed: $e');
    }
  }

  /// Clean test data (for development only)
  static Future<void> cleanTestData() async {
    if (!kDebugMode) {
      AppLogger.warning('Test data cleanup is only available in debug mode');
      return;
    }
    
    AppLogger.warning('🧹 Test data cleanup would remove all user data');
    AppLogger.warning('This operation is not implemented for safety');
  }
}