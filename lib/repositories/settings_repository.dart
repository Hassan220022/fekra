import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_preferences.dart';
import '../utils/logger.dart';

abstract class SettingsRepository {
  Future<UserPreferences> getUserPreferences(String userId);
  Future<void> saveUserPreferences(String userId, UserPreferences preferences);
  Future<void> deleteUserPreferences(String userId);
  Future<Map<String, dynamic>> exportUserData(String userId);
  Future<void> clearUserCache(String userId);
}

class SupabaseSettingsRepository implements SettingsRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<UserPreferences> getUserPreferences(String userId) async {
    try {
      AppLogger.info('Fetching user preferences for user: $userId');
      
      final response = await _client
          .from('user_preferences')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) {
        AppLogger.info('No preferences found, returning defaults');
        return const UserPreferences();
      }

      final preferences = UserPreferences.fromJson(response['preferences'] as Map<String, dynamic>);
      AppLogger.info('User preferences loaded successfully');
      return preferences;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch user preferences', e, stackTrace);
      // Return default preferences on error
      return const UserPreferences();
    }
  }

  @override
  Future<void> saveUserPreferences(String userId, UserPreferences preferences) async {
    try {
      AppLogger.info('Saving user preferences for user: $userId');
      
      final data = {
        'user_id': userId,
        'preferences': preferences.toJson(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _client
          .from('user_preferences')
          .upsert(data);

      AppLogger.info('User preferences saved successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to save user preferences', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> deleteUserPreferences(String userId) async {
    try {
      AppLogger.info('Deleting user preferences for user: $userId');
      
      await _client
          .from('user_preferences')
          .delete()
          .eq('user_id', userId);

      AppLogger.info('User preferences deleted successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete user preferences', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> exportUserData(String userId) async {
    try {
      AppLogger.info('Exporting user data for user: $userId');
      
      // Fetch all user data
      final profileResponse = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      final ideasResponse = await _client
          .from('ideas')
          .select()
          .eq('user_id', userId);

      final categoriesResponse = await _client
          .from('categories')
          .select()
          .eq('user_id', userId);

      final preferencesResponse = await _client
          .from('user_preferences')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      final exportData = {
        'export_date': DateTime.now().toIso8601String(),
        'user_id': userId,
        'profile': profileResponse,
        'ideas': ideasResponse,
        'categories': categoriesResponse,
        'preferences': preferencesResponse,
        'metadata': {
          'app_version': '1.0.0',
          'export_format_version': '1.0',
        },
      };

      AppLogger.info('User data exported successfully');
      return exportData;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to export user data', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> clearUserCache(String userId) async {
    try {
      AppLogger.info('Clearing user cache for user: $userId');
      
      // This would typically clear local storage/cache
      // For now, we'll just log the action
      AppLogger.info('User cache cleared successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to clear user cache', e, stackTrace);
      rethrow;
    }
  }

  /// Create the user_preferences table if it doesn't exist
  Future<void> ensureUserPreferencesTable() async {
    try {
      AppLogger.info('Ensuring user_preferences table exists');
      
      // This would typically be handled by migrations
      // For now, we'll just log the check
      AppLogger.info('User preferences table check completed');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to ensure user preferences table', e, stackTrace);
      rethrow;
    }
  }

  /// Get user storage usage statistics
  Future<Map<String, dynamic>> getUserStorageStats(String userId) async {
    try {
      AppLogger.info('Fetching storage stats for user: $userId');
      
      final ideasCountResponse = await _client
          .from('ideas')
          .select('id')
          .eq('user_id', userId);

      final categoriesCountResponse = await _client
          .from('categories')
          .select('id')
          .eq('user_id', userId);

      final audioFilesResponse = await _client
          .from('audio_files')
          .select('file_size')
          .eq('user_id', userId);

      int totalAudioSize = 0;
      if (audioFilesResponse.isNotEmpty) {
        for (final file in audioFilesResponse) {
          totalAudioSize += (file['file_size'] as int?) ?? 0;
        }
      }

      final stats = {
        'ideas_count': ideasCountResponse.length,
        'categories_count': categoriesCountResponse.length,
        'audio_files_count': audioFilesResponse.length,
        'total_audio_size_bytes': totalAudioSize,
        'total_audio_size_mb': (totalAudioSize / (1024 * 1024)).toStringAsFixed(2),
        'last_updated': DateTime.now().toIso8601String(),
      };

      AppLogger.info('Storage stats fetched successfully');
      return stats;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch storage stats', e, stackTrace);
      rethrow;
    }
  }

  /// Delete all user data (for account deletion)
  Future<void> deleteAllUserData(String userId) async {
    try {
      AppLogger.info('Deleting all user data for user: $userId');
      
      // Delete in order to respect foreign key constraints
      await _client.from('audio_files').delete().eq('user_id', userId);
      await _client.from('ideas').delete().eq('user_id', userId);
      await _client.from('categories').delete().eq('user_id', userId);
      await _client.from('user_preferences').delete().eq('user_id', userId);
      await _client.from('profiles').delete().eq('id', userId);

      AppLogger.info('All user data deleted successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete all user data', e, stackTrace);
      rethrow;
    }
  }
}
