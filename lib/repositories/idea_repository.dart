import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/idea.dart';
import '../services/supabase_service.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';

abstract class IdeaRepository {
  Future<List<Idea>> getAllIdeas();
  Future<List<Idea>> getIdeasPaginated({required int page, required int limit});
  Future<Idea?> getIdeaById(String id);
  Future<Idea> saveIdea(Idea idea);
  Future<Idea> updateIdea(Idea idea);
  Future<void> deleteIdea(String id);
  Future<List<Idea>> searchIdeas(String query);
  Future<List<Idea>> getIdeasByCategory(String categoryId);
  Future<List<Idea>> getIdeasByStatus(IdeaStatus status);
  Stream<List<Idea>> watchIdeas();
  Stream<Idea?> watchIdea(String id);
}

class SupabaseIdeaRepository implements IdeaRepository {
  final SupabaseService _supabaseService = SupabaseService.instance;
  
  SupabaseClient get _client => _supabaseService.client;
  String get _tableName => 'ideas';

  @override
  Future<List<Idea>> getAllIdeas() async {
    try {
      AppLogger.info('Fetching all ideas');

      final response = await _client
          .from(_tableName)
          .select()
          .order('created_at', ascending: false);

      final ideas = (response as List)
          .map((json) => Idea.fromJson(json))
          .toList();

      AppLogger.info('Fetched ${ideas.length} ideas');
      return ideas;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch ideas', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch ideas',
        details: e.toString(),
      );
    }
  }

  @override
  Future<List<Idea>> getIdeasPaginated({required int page, required int limit}) async {
    try {
      AppLogger.info('Fetching ideas page $page with limit $limit');

      final offset = page * limit;
      final response = await _client
          .from(_tableName)
          .select()
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final ideas = (response as List)
          .map((json) => Idea.fromJson(json))
          .toList();

      AppLogger.info('Fetched ${ideas.length} ideas for page $page');
      return ideas;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch paginated ideas', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch ideas',
        details: e.toString(),
      );
    }
  }

  @override
  Future<Idea?> getIdeaById(String id) async {
    try {
      AppLogger.info('Fetching idea with id: $id');
      
      final response = await _client
          .from(_tableName)
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) {
        AppLogger.info('Idea not found: $id');
        return null;
      }

      final idea = Idea.fromJson(response);
      AppLogger.info('Fetched idea: ${idea.title}');
      return idea;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch idea', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch idea',
        details: e.toString(),
      );
    }
  }

  @override
  Future<Idea> saveIdea(Idea idea) async {
    try {
      AppLogger.info('Saving new idea: ${idea.title}');

      // Use model's built-in serialization (already handles snake_case)
      final ideaData = idea.toJson();
      ideaData['user_id'] = _supabaseService.currentUser?.id;

      final response = await _client
          .from(_tableName)
          .insert(ideaData)
          .select()
          .single();

      final savedIdea = Idea.fromJson(response);
      AppLogger.info('Saved idea successfully: ${savedIdea.id}');
      return savedIdea;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to save idea', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to save idea',
        details: e.toString(),
      );
    }
  }

  @override
  Future<Idea> updateIdea(Idea idea) async {
    try {
      AppLogger.info('Updating idea: ${idea.id}');

      final ideaData = idea.toJson();
      ideaData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from(_tableName)
          .update(ideaData)
          .eq('id', idea.id)
          .select()
          .single();

      final updatedIdea = Idea.fromJson(response);
      AppLogger.info('Updated idea successfully: ${updatedIdea.id}');
      return updatedIdea;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to update idea', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to update idea',
        details: e.toString(),
      );
    }
  }

  @override
  Future<void> deleteIdea(String id) async {
    try {
      AppLogger.info('Deleting idea: $id');
      
      await _client
          .from(_tableName)
          .delete()
          .eq('id', id);

      AppLogger.info('Deleted idea successfully: $id');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete idea', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to delete idea',
        details: e.toString(),
      );
    }
  }

  @override
  Future<List<Idea>> searchIdeas(String query) async {
    try {
      AppLogger.info('Searching ideas with query: $query');
      
      final response = await _client
          .rpc('search_ideas', params: {'search_query': query});

      final ideas = (response as List)
          .map((json) => Idea.fromJson(json))
          .toList();

      AppLogger.info('Found ${ideas.length} ideas matching query');
      return ideas;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to search ideas', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to search ideas',
        details: e.toString(),
      );
    }
  }

  @override
  Future<List<Idea>> getIdeasByCategory(String categoryId) async {
    try {
      AppLogger.info('Fetching ideas for category: $categoryId');
      
      final response = await _client
          .rpc('get_ideas_by_category', params: {'category_id_param': categoryId});

      final ideas = (response as List)
          .map((json) => Idea.fromJson(json))
          .toList();

      AppLogger.info('Found ${ideas.length} ideas in category');
      return ideas;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch ideas by category', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch ideas by category',
        details: e.toString(),
      );
    }
  }

  @override
  Future<List<Idea>> getIdeasByStatus(IdeaStatus status) async {
    try {
      AppLogger.info('Fetching ideas with status: $status');
      
      final response = await _client
          .from(_tableName)
          .select()
          .eq('status', status.name)
          .order('created_at', ascending: false);

      final ideas = (response as List)
          .map((json) => Idea.fromJson(json))
          .toList();

      AppLogger.info('Found ${ideas.length} ideas with status: $status');
      return ideas;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch ideas by status', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch ideas by status',
        details: e.toString(),
      );
    }
  }

  @override
  Stream<List<Idea>> watchIdeas() {
    try {
      AppLogger.info('Setting up real-time ideas stream');
      
      return _client
          .from(_tableName)
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false)
          .map((data) => data.map((json) => Idea.fromJson(json)).toList());
    } catch (e, stackTrace) {
      AppLogger.error('Failed to setup ideas stream', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to setup real-time updates',
        details: e.toString(),
      );
    }
  }

  @override
  Stream<Idea?> watchIdea(String id) {
    try {
      AppLogger.info('Setting up real-time stream for idea: $id');
      
      return _client
          .from(_tableName)
          .stream(primaryKey: ['id'])
          .eq('id', id)
          .map((data) {
            if (data.isEmpty) return null;
            return Idea.fromJson(data.first);
          });
    } catch (e, stackTrace) {
      AppLogger.error('Failed to setup idea stream', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to setup real-time updates for idea',
        details: e.toString(),
      );
    }
  }

  // Additional utility methods
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      AppLogger.info('Fetching user statistics');
      
      final response = await _client.rpc('get_user_stats');
      
      AppLogger.info('Fetched user statistics successfully');
      return response as Map<String, dynamic>;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch user statistics', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch statistics',
        details: e.toString(),
      );
    }
  }

  Future<List<Idea>> getRecentIdeas({int limit = 10}) async {
    try {
      AppLogger.info('Fetching recent ideas (limit: $limit)');
      
      final response = await _client
          .from(_tableName)
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      final ideas = (response as List)
          .map((json) => Idea.fromJson(json))
          .toList();

      AppLogger.info('Fetched ${ideas.length} recent ideas');
      return ideas;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch recent ideas', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch recent ideas',
        details: e.toString(),
      );
    }
  }


}