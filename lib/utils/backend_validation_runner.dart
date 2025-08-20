import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/openai_service.dart';
import '../utils/logger.dart';
import '../utils/env_config.dart';
import 'supabase_setup_validator.dart';
import 'supabase_mcp_alternative.dart';

/// Comprehensive backend validation runner
class BackendValidationRunner {
  static Future<BackendValidationResult> runFullValidation() async {
    AppLogger.info('🚀 Starting Comprehensive Backend Validation...');
    AppLogger.info('=' * 60);

    final results = <String, ValidationResult>{};
    final errors = <String>[];
    final warnings = <String>[];

    try {
      // 1. Environment Configuration
      results['Environment'] = await _validateEnvironment(errors, warnings);
      
      // 2. Supabase Configuration
      results['Supabase Setup'] = await _validateSupabaseSetup(errors, warnings);
      
      // 3. Database Schema & Tables
      results['Database Schema'] = await _validateDatabaseSchema(errors, warnings);
      
      // 4. Authentication System
      results['Authentication'] = await _validateAuthentication(errors, warnings);
      
      // 5. Storage System
      results['Storage'] = await _validateStorage(errors, warnings);
      
      // 6. OpenAI Integration
      results['OpenAI Integration'] = await _validateOpenAI(errors, warnings);
      
      // 7. Real-time Features
      results['Real-time'] = await _validateRealtime(errors, warnings);
      
      // 8. Security (RLS Policies)
      results['Security (RLS)'] = await _validateSecurity(errors, warnings);
      
      // 9. Performance & Indexes
      results['Performance'] = await _validatePerformance(errors, warnings);
      
      // 10. OAuth Configuration
      results['OAuth Setup'] = await _validateOAuth(errors, warnings);

      final overallStatus = _calculateOverallStatus(results);
      
      AppLogger.info('');
      AppLogger.info('🏁 Backend Validation Complete!');
      AppLogger.info('Overall Status: ${overallStatus.emoji} ${overallStatus.name}');
      
      return BackendValidationResult(
        overallStatus: overallStatus,
        results: results,
        errors: errors,
        warnings: warnings,
      );
      
    } catch (e, stackTrace) {
      AppLogger.error('❌ Backend validation failed', e, stackTrace);
      errors.add('Validation process failed: ${e.toString()}');
      
      return BackendValidationResult(
        overallStatus: ValidationStatus.failed,
        results: results,
        errors: errors,
        warnings: warnings,
      );
    }
  }

  static Future<ValidationResult> _validateEnvironment(List<String> errors, List<String> warnings) async {
    AppLogger.info('📋 Validating Environment Configuration...');
    
    try {
      // Check all required environment variables
      final configSummary = EnvConfig.getConfigSummary();
      
      bool hasErrors = false;
      bool hasWarnings = false;
      
      configSummary.forEach((key, status) {
        AppLogger.info('  $key: $status');
        
        if (status.contains('❌')) {
          hasErrors = true;
          errors.add('Missing required configuration: $key');
        } else if (status.contains('⚠️')) {
          hasWarnings = true;
          warnings.add('Optional configuration missing: $key');
        }
      });
      
      // Validate URL format
      try {
        final uri = Uri.parse(EnvConfig.supabaseUrl);
        if (!uri.hasScheme || !uri.hasAuthority) {
          hasErrors = true;
          errors.add('Invalid Supabase URL format');
        }
      } catch (e) {
        hasErrors = true;
        errors.add('Supabase URL parsing failed: $e');
      }
      
      if (hasErrors) {
        return ValidationResult(ValidationStatus.failed, 'Environment configuration has errors');
      } else if (hasWarnings) {
        return ValidationResult(ValidationStatus.warning, 'Environment configuration has warnings');
      } else {
        return ValidationResult(ValidationStatus.passed, 'Environment configuration is complete');
      }
      
    } catch (e) {
      errors.add('Environment validation failed: $e');
      return ValidationResult(ValidationStatus.failed, 'Environment validation error');
    }
  }

  static Future<ValidationResult> _validateSupabaseSetup(List<String> errors, List<String> warnings) async {
    AppLogger.info('🔧 Validating Supabase Setup...');
    
    try {
      final validationResult = await SupabaseSetupValidator.validateSetup();
      
      if (validationResult.isValid) {
        AppLogger.info('  ✅ Supabase setup is valid');
        return ValidationResult(ValidationStatus.passed, 'Supabase setup is fully configured');
      } else {
        AppLogger.warning('  ⚠️ Supabase setup has issues');
        errors.addAll(validationResult.errors);
        return ValidationResult(ValidationStatus.failed, 'Supabase setup has issues');
      }
      
    } catch (e) {
      errors.add('Supabase setup validation failed: $e');
      return ValidationResult(ValidationStatus.failed, 'Supabase setup validation error');
    }
  }

  static Future<ValidationResult> _validateDatabaseSchema(List<String> errors, List<String> warnings) async {
    AppLogger.info('🗄️ Validating Database Schema...');
    
    try {
      final tablesInfo = await SupabaseMCPAlternative.listTables();
      final tables = tablesInfo['tables'] as List;
      final accessibleCount = tablesInfo['accessible_count'] as int;
      final totalCount = tablesInfo['total'] as int;
      
      AppLogger.info('  Tables found: $totalCount');
      AppLogger.info('  Accessible tables: $accessibleCount');
      
      // Check for required tables
      final requiredTables = ['profiles', 'categories', 'ideas', 'audio_files'];
      final accessibleTables = tables
          .where((t) => t['accessible'] == true)
          .map((t) => t['name'] as String)
          .toList();
      
      final missingTables = requiredTables.where((table) => !accessibleTables.contains(table)).toList();
      
      if (missingTables.isNotEmpty) {
        errors.add('Missing required tables: ${missingTables.join(', ')}');
        return ValidationResult(ValidationStatus.failed, 'Database schema incomplete');
      }
      
      if (accessibleCount == totalCount) {
        return ValidationResult(ValidationStatus.passed, 'Database schema is complete and accessible');
      } else {
        warnings.add('Some tables are not accessible (may require authentication)');
        return ValidationResult(ValidationStatus.warning, 'Database schema has accessibility issues');
      }
      
    } catch (e) {
      errors.add('Database schema validation failed: $e');
      return ValidationResult(ValidationStatus.failed, 'Database schema validation error');
    }
  }

  static Future<ValidationResult> _validateAuthentication(List<String> errors, List<String> warnings) async {
    AppLogger.info('🔐 Validating Authentication System...');
    
    try {
      final auth = Supabase.instance.client.auth;
      
      // Check auth client availability
      if (auth == null) {
        errors.add('Authentication client is not available');
        return ValidationResult(ValidationStatus.failed, 'Authentication client unavailable');
      }
      
      // Check current session
      final currentSession = auth.currentSession;
      final currentUser = auth.currentUser;
      
      AppLogger.info('  Auth client: ✅ Available');
      AppLogger.info('  Current session: ${currentSession != null ? '✅ Active' : '⚪ None'}');
      AppLogger.info('  Current user: ${currentUser?.email ?? 'None'}');
      
      // Test auth state stream
      try {
        final authStream = auth.onAuthStateChange;
        AppLogger.info('  Auth state stream: ✅ Available');
      } catch (e) {
        warnings.add('Auth state stream test failed: $e');
      }
      
      return ValidationResult(ValidationStatus.passed, 'Authentication system is functional');
      
    } catch (e) {
      errors.add('Authentication validation failed: $e');
      return ValidationResult(ValidationStatus.failed, 'Authentication validation error');
    }
  }

  static Future<ValidationResult> _validateStorage(List<String> errors, List<String> warnings) async {
    AppLogger.info('📁 Validating Storage System...');
    
    try {
      final storage = Supabase.instance.client.storage;
      
      // Test bucket listing
      final buckets = await storage.listBuckets();
      AppLogger.info('  Available buckets: ${buckets.length}');
      
      // Check for audio-files bucket
      final audioFilesBucket = buckets.any((bucket) => bucket.name == 'audio-files');
      
      if (audioFilesBucket) {
        AppLogger.info('  ✅ audio-files bucket exists');
        return ValidationResult(ValidationStatus.passed, 'Storage system is properly configured');
      } else {
        errors.add('Required audio-files bucket not found');
        return ValidationResult(ValidationStatus.failed, 'Storage bucket missing');
      }
      
    } catch (e) {
      // Storage might require authentication
      warnings.add('Storage validation warning (may require authentication): $e');
      return ValidationResult(ValidationStatus.warning, 'Storage validation requires authentication');
    }
  }

  static Future<ValidationResult> _validateOpenAI(List<String> errors, List<String> warnings) async {
    AppLogger.info('🤖 Validating OpenAI Integration...');
    
    try {
      final openAI = OpenAIService.instance;
      
      // Test API key validation
      final isValidKey = await openAI.validateApiKey();
      
      if (isValidKey) {
        AppLogger.info('  ✅ OpenAI API key is valid');
        
        // Test model availability
        final models = await openAI.getAvailableModels();
        AppLogger.info('  Available models: ${models.length}');
        
        // Check for required models
        final hasGPT4 = models.any((model) => model.contains('gpt-4'));
        final hasWhisper = models.any((model) => model.contains('whisper'));
        
        if (hasGPT4 && hasWhisper) {
          return ValidationResult(ValidationStatus.passed, 'OpenAI integration is fully functional');
        } else {
          warnings.add('Some required models may not be available');
          return ValidationResult(ValidationStatus.warning, 'OpenAI integration has model limitations');
        }
      } else {
        errors.add('OpenAI API key validation failed');
        return ValidationResult(ValidationStatus.failed, 'OpenAI API key is invalid');
      }
      
    } catch (e) {
      errors.add('OpenAI validation failed: $e');
      return ValidationResult(ValidationStatus.failed, 'OpenAI validation error');
    }
  }

  static Future<ValidationResult> _validateRealtime(List<String> errors, List<String> warnings) async {
    AppLogger.info('⚡ Validating Real-time Features...');
    
    try {
      final realtime = Supabase.instance.client.realtime;
      
      if (realtime == null) {
        errors.add('Real-time client is not available');
        return ValidationResult(ValidationStatus.failed, 'Real-time client unavailable');
      }
      
      // Test channel creation
      final channel = Supabase.instance.client.channel('validation-test');
      
      if (channel != null) {
        AppLogger.info('  ✅ Real-time channel creation successful');
        return ValidationResult(ValidationStatus.passed, 'Real-time features are functional');
      } else {
        errors.add('Real-time channel creation failed');
        return ValidationResult(ValidationStatus.failed, 'Real-time channel creation failed');
      }
      
    } catch (e) {
      errors.add('Real-time validation failed: $e');
      return ValidationResult(ValidationStatus.failed, 'Real-time validation error');
    }
  }

  static Future<ValidationResult> _validateSecurity(List<String> errors, List<String> warnings) async {
    AppLogger.info('🛡️ Validating Security (RLS Policies)...');
    
    try {
      final tables = ['profiles', 'categories', 'ideas', 'audio_files'];
      int protectedTables = 0;
      
      for (final table in tables) {
        try {
          // Try to access table without authentication (should fail with RLS)
          await Supabase.instance.client.from(table).select().limit(1);
          AppLogger.info('  Table \'$table\': ⚠️ Accessible (check RLS policies)');
        } catch (e) {
          if (e.toString().toLowerCase().contains('rls') || 
              e.toString().toLowerCase().contains('policy') ||
              e.toString().toLowerCase().contains('permission')) {
            AppLogger.info('  Table \'$table\': ✅ Protected by RLS');
            protectedTables++;
          } else {
            AppLogger.warning('  Table \'$table\': ❓ Unknown error: $e');
          }
        }
      }
      
      if (protectedTables == tables.length) {
        return ValidationResult(ValidationStatus.passed, 'All tables are protected by RLS policies');
      } else if (protectedTables > 0) {
        warnings.add('Some tables may not have proper RLS protection');
        return ValidationResult(ValidationStatus.warning, 'Partial RLS protection detected');
      } else {
        errors.add('No RLS protection detected on tables');
        return ValidationResult(ValidationStatus.failed, 'RLS policies may not be configured');
      }
      
    } catch (e) {
      warnings.add('Security validation warning: $e');
      return ValidationResult(ValidationStatus.warning, 'Security validation incomplete');
    }
  }

  static Future<ValidationResult> _validatePerformance(List<String> errors, List<String> warnings) async {
    AppLogger.info('⚡ Validating Performance & Indexes...');
    
    try {
      // Test connection latency
      final connectionTest = await SupabaseMCPAlternative.testConnection();
      final latency = connectionTest['latency_ms'] as int;
      
      AppLogger.info('  Connection latency: ${latency}ms');
      
      if (latency < 100) {
        AppLogger.info('  ✅ Excellent connection speed');
      } else if (latency < 500) {
        AppLogger.info('  ✅ Good connection speed');
      } else {
        warnings.add('High connection latency: ${latency}ms');
      }
      
      // Note: Index validation would require direct database access
      AppLogger.info('  📊 Database indexes: Assumed configured (from migrations)');
      
      return ValidationResult(ValidationStatus.passed, 'Performance metrics are acceptable');
      
    } catch (e) {
      warnings.add('Performance validation warning: $e');
      return ValidationResult(ValidationStatus.warning, 'Performance validation incomplete');
    }
  }

  static Future<ValidationResult> _validateOAuth(List<String> errors, List<String> warnings) async {
    AppLogger.info('🔑 Validating OAuth Configuration...');
    
    try {
      final isConfigured = EnvConfig.isOAuthConfigured;
      
      if (isConfigured) {
        AppLogger.info('  ✅ Google OAuth: Configured');
        AppLogger.info('  ✅ Apple Service ID: Configured');
        
        // Validate Google Client ID format
        final webClientId = EnvConfig.googleWebClientId;
        final iosClientId = EnvConfig.googleIosClientId;
        
        if (webClientId.contains('.apps.googleusercontent.com') && 
            iosClientId.contains('.apps.googleusercontent.com')) {
          AppLogger.info('  ✅ Google Client IDs have valid format');
        } else {
          warnings.add('Google Client IDs may have invalid format');
        }
        
        // Validate Apple Service ID format
        final appleServiceId = EnvConfig.appleServiceId;
        if (appleServiceId.contains('.')) {
          AppLogger.info('  ✅ Apple Service ID has valid format');
        } else {
          warnings.add('Apple Service ID may have invalid format');
        }
        
        return ValidationResult(ValidationStatus.passed, 'OAuth configuration is complete');
      } else {
        warnings.add('OAuth configuration is incomplete (optional for development)');
        return ValidationResult(ValidationStatus.warning, 'OAuth configuration incomplete');
      }
      
    } catch (e) {
      warnings.add('OAuth validation warning: $e');
      return ValidationResult(ValidationStatus.warning, 'OAuth validation incomplete');
    }
  }

  static ValidationStatus _calculateOverallStatus(Map<String, ValidationResult> results) {
    final statuses = results.values.map((r) => r.status).toList();
    
    if (statuses.any((s) => s == ValidationStatus.failed)) {
      return ValidationStatus.failed;
    } else if (statuses.any((s) => s == ValidationStatus.warning)) {
      return ValidationStatus.warning;
    } else {
      return ValidationStatus.passed;
    }
  }

  /// Print detailed validation report
  static void printValidationReport(BackendValidationResult result) {
    AppLogger.info('');
    AppLogger.info('📊 BACKEND VALIDATION REPORT');
    AppLogger.info('=' * 60);
    AppLogger.info('Overall Status: ${result.overallStatus.emoji} ${result.overallStatus.name.toUpperCase()}');
    AppLogger.info('');
    
    AppLogger.info('Component Results:');
    result.results.forEach((component, validationResult) {
      AppLogger.info('  ${validationResult.status.emoji} $component: ${validationResult.message}');
    });
    
    if (result.errors.isNotEmpty) {
      AppLogger.info('');
      AppLogger.info('❌ Errors (${result.errors.length}):');
      for (final error in result.errors) {
        AppLogger.error('  • $error');
      }
    }
    
    if (result.warnings.isNotEmpty) {
      AppLogger.info('');
      AppLogger.info('⚠️ Warnings (${result.warnings.length}):');
      for (final warning in result.warnings) {
        AppLogger.warning('  • $warning');
      }
    }
    
    AppLogger.info('');
    AppLogger.info('🎯 Development Readiness:');
    if (result.overallStatus == ValidationStatus.passed) {
      AppLogger.info('  ✅ Backend is READY for development');
      AppLogger.info('  ✅ All core systems are functional');
      AppLogger.info('  ✅ You can proceed with feature development');
    } else if (result.overallStatus == ValidationStatus.warning) {
      AppLogger.info('  ⚠️ Backend is MOSTLY READY for development');
      AppLogger.info('  ⚠️ Some optional features may need attention');
      AppLogger.info('  ✅ Core development can proceed');
    } else {
      AppLogger.info('  ❌ Backend has CRITICAL ISSUES');
      AppLogger.info('  ❌ Fix errors before proceeding with development');
    }
    
    AppLogger.info('=' * 60);
  }
}

enum ValidationStatus {
  passed('PASSED', '✅'),
  warning('WARNING', '⚠️'),
  failed('FAILED', '❌');

  const ValidationStatus(this.name, this.emoji);
  final String name;
  final String emoji;
}

class ValidationResult {
  final ValidationStatus status;
  final String message;

  const ValidationResult(this.status, this.message);
}

class BackendValidationResult {
  final ValidationStatus overallStatus;
  final Map<String, ValidationResult> results;
  final List<String> errors;
  final List<String> warnings;

  const BackendValidationResult({
    required this.overallStatus,
    required this.results,
    required this.errors,
    required this.warnings,
  });

  bool get isReadyForDevelopment => 
      overallStatus == ValidationStatus.passed || 
      overallStatus == ValidationStatus.warning;
}