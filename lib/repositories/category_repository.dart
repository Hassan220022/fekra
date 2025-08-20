import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category.dart';
import '../services/supabase_service.dart';
import '../utils/logger.dart';
import '../utils/app_error.dart';

abstract class CategoryRepository {
  Future<List<Category>> getAllCategories();
  Future<Category?> getCategoryById(String id);
  Future<Category> saveCategory(Category category);
  Future<Category> updateCategory(Category category);
  Future<void> deleteCategory(String id);
  Future<List<Category>> getDefaultCategories();
  Future<List<Category>> getCustomCategories();
  Stream<List<Category>> watchCategories();
}

class SupabaseCategoryRepository implements CategoryRepository {
  final SupabaseService _supabaseService = SupabaseService.instance;
  
  SupabaseClient get _client => _supabaseService.client;
  String get _tableName => 'categories';

  @override
  Future<List<Category>> getAllCategories() async {
    try {
      AppLogger.info('Fetching all categories');
      
      final response = await _client
          .from(_tableName)
          .select()
          .order('is_default', ascending: false)
          .order('name', ascending: true);

      final categories = (response as List)
          .map((json) => Category.fromJson(json))
          .toList();

      AppLogger.info('Fetched ${categories.length} categories');
      return categories;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch categories', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch categories',
        details: e.toString(),
      );
    }
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    try {
      AppLogger.info('Fetching category with id: $id');
      
      final response = await _client
          .from(_tableName)
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) {
        AppLogger.info('Category not found: $id');
        return null;
      }

      final category = Category.fromJson(response);
      AppLogger.info('Fetched category: ${category.name}');
      return category;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch category', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch category',
        details: e.toString(),
      );
    }
  }

  @override
  Future<Category> saveCategory(Category category) async {
    try {
      AppLogger.info('Saving new category: ${category.name}');
      
      final categoryData = category.toJson();
      categoryData['user_id'] = _supabaseService.currentUser?.id;
      
      final response = await _client
          .from(_tableName)
          .insert(categoryData)
          .select()
          .single();

      final savedCategory = Category.fromJson(response);
      AppLogger.info('Saved category successfully: ${savedCategory.id}');
      return savedCategory;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to save category', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to save category',
        details: e.toString(),
      );
    }
  }

  @override
  Future<Category> updateCategory(Category category) async {
    try {
      AppLogger.info('Updating category: ${category.id}');
      
      final categoryData = category.toJson();
      categoryData['updated_at'] = DateTime.now().toIso8601String();
      
      final response = await _client
          .from(_tableName)
          .update(categoryData)
          .eq('id', category.id)
          .select()
          .single();

      final updatedCategory = Category.fromJson(response);
      AppLogger.info('Updated category successfully: ${updatedCategory.id}');
      return updatedCategory;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to update category', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to update category',
        details: e.toString(),
      );
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    try {
      AppLogger.info('Deleting category: $id');
      
      // Check if category is default
      final category = await getCategoryById(id);
      if (category?.isDefault == true) {
        throw AppError.storage(
          message: 'Cannot delete default category',
          details: 'Default categories cannot be deleted',
        );
      }
      
      await _client
          .from(_tableName)
          .delete()
          .eq('id', id);

      AppLogger.info('Deleted category successfully: $id');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete category', e, stackTrace);
      if (e is AppError) rethrow;
      throw AppError.storage(
        message: 'Failed to delete category',
        details: e.toString(),
      );
    }
  }

  @override
  Future<List<Category>> getDefaultCategories() async {
    try {
      AppLogger.info('Fetching default categories');
      
      final response = await _client
          .from(_tableName)
          .select()
          .eq('is_default', true)
          .order('name', ascending: true);

      final categories = (response as List)
          .map((json) => Category.fromJson(json))
          .toList();

      AppLogger.info('Fetched ${categories.length} default categories');
      return categories;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch default categories', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch default categories',
        details: e.toString(),
      );
    }
  }

  @override
  Future<List<Category>> getCustomCategories() async {
    try {
      AppLogger.info('Fetching custom categories');
      
      final response = await _client
          .from(_tableName)
          .select()
          .eq('is_default', false)
          .order('name', ascending: true);

      final categories = (response as List)
          .map((json) => Category.fromJson(json))
          .toList();

      AppLogger.info('Fetched ${categories.length} custom categories');
      return categories;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch custom categories', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch custom categories',
        details: e.toString(),
      );
    }
  }

  @override
  Stream<List<Category>> watchCategories() {
    try {
      AppLogger.info('Setting up real-time categories stream');
      
      return _client
          .from(_tableName)
          .stream(primaryKey: ['id'])
          .order('is_default', ascending: false)
          .order('name', ascending: true)
          .map((data) => data.map((json) => Category.fromJson(json)).toList());
    } catch (e, stackTrace) {
      AppLogger.error('Failed to setup categories stream', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to setup real-time updates',
        details: e.toString(),
      );
    }
  }

  // Additional utility methods
  Future<bool> categoryNameExists(String name, {String? excludeId}) async {
    try {
      AppLogger.info('Checking if category name exists: $name');
      
      var query = _client
          .from(_tableName)
          .select('id')
          .eq('name', name);
      
      if (excludeId != null) {
        query = query.neq('id', excludeId);
      }
      
      final response = await query.maybeSingle();
      
      final exists = response != null;
      AppLogger.info('Category name exists: $exists');
      return exists;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to check category name', e, stackTrace);
      return false;
    }
  }

  Future<int> getCategoryUsageCount(String categoryId) async {
    try {
      AppLogger.info('Getting usage count for category: $categoryId');
      
      final response = await _client
          .from('ideas')
          .select('id')
          .contains('category_ids', [categoryId]);

      final count = response.length;
      AppLogger.info('Category usage count: $count');
      return count;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to get category usage count', e, stackTrace);
      return 0;
    }
  }

  Future<List<Category>> getCategoriesWithUsageCount() async {
    try {
      AppLogger.info('Fetching categories with usage count');
      
      final categories = await getAllCategories();
      
      // This could be optimized with a single query, but for now we'll do it separately
      for (var category in categories) {
        final usageCount = await getCategoryUsageCount(category.id);
        // Note: We'd need to extend the Category model to include usage count
        // For now, we'll just log it
        AppLogger.info('Category ${category.name} used in $usageCount ideas');
      }
      
      return categories;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to fetch categories with usage count', e, stackTrace);
      throw AppError.storage(
        message: 'Failed to fetch categories with usage statistics',
        details: e.toString(),
      );
    }
  }
}