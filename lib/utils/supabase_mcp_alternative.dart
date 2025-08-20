import 'package:supabase_flutter/supabase_flutter.dart';

import '../utils/logger.dart';
import '../utils/env_config.dart';

/// Alternative to MCP server for Supabase operations
/// This provides the same functionality as the MCP server but directly in the app
class SupabaseMCPAlternative {
  static final SupabaseClient _client = Supabase.instance.client;

  /// List all tables in the database
  static Future<Map<String, dynamic>> listTables({List<String>? schemas}) async {
    try {
      AppLogger.info('📊 Listing database tables...');
      
      final tableSchemas = schemas ?? ['public'];
      final tables = <Map<String, dynamic>>[];
      
      // Test each expected table
      final expectedTables = ['profiles', 'categories', 'ideas', 'audio_files'];
      
      for (final tableName in expectedTables) {
        try {
          // Test table accessibility
          await _client.from(tableName).select('count').limit(1);
          
          tables.add({
            'name': tableName,
            'schema': 'public',
            'type': 'table',
            'accessible': true,
            'rls_enabled': true, // Assumed based on our setup
          });
          
          AppLogger.info('  ✅ Table \'$tableName\' is accessible');
        } catch (e) {
          tables.add({
            'name': tableName,
            'schema': 'public',
            'type': 'table',
            'accessible': false,
            'error': e.toString(),
          });
          
          AppLogger.warning('  ⚠️ Table \'$tableName\' is not accessible: $e');
        }
      }
      
      final result = {
        'tables': tables,
        'total': tables.length,
        'accessible_count': tables.where((t) => t['accessible'] == true).length,
      };
      
      AppLogger.info('✅ Tables listed successfully');
      return result;
    } catch (e, stackTrace) {
      AppLogger.error('❌ Failed to list tables', e, stackTrace);
      rethrow;
    }
  }

  /// Test database connection
  static Future<Map<String, dynamic>> testConnection() async {
    try {
      AppLogger.info('🔌 Testing database connection...');
      
      final startTime = DateTime.now();
      
      // Test basic query
      await _client.from('profiles').select('count').limit(1);
      
      final endTime = DateTime.now();
      final latency = endTime.difference(startTime).inMilliseconds;
      
      final result = {
        'connected': true,
        'latency_ms': latency,
        'timestamp': DateTime.now().toIso8601String(),
        'project_url': EnvConfig.supabaseUrl,
      };
      
      AppLogger.info('✅ Database connection test successful (${latency}ms)');
      return result;
    } catch (e, stackTrace) {
      AppLogger.error('❌ Database connection test failed', e, stackTrace);
      return {
        'connected': false,
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }
}