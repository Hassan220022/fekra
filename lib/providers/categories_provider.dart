import 'package:flutter/foundation.dart';
import '../models/category.dart' as models;
import '../repositories/category_repository.dart';
import '../utils/logger.dart';

class CategoriesProvider extends ChangeNotifier {
  final CategoryRepository _categoryRepository;

  List<models.Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  CategoriesProvider(this._categoryRepository);

  // Getters
  List<models.Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasCategories => _categories.isNotEmpty;

  // Methods
  Future<void> loadCategories() async {
    try {
      _setLoading(true);
      _clearError();

      AppLogger.info('Loading categories...');
      _categories = await _categoryRepository.getAllCategories();
      AppLogger.info('Loaded ${_categories.length} categories');

      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load categories', e, stackTrace);
      _setError('Failed to load categories. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createCategory(models.Category category) async {
    try {
      _setLoading(true);
      _clearError();

      final createdCategory = await _categoryRepository.saveCategory(category);
      _categories.add(createdCategory);

      AppLogger.info('Created category: ${createdCategory.name}');
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to create category', e, stackTrace);
      _setError('Failed to create category. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateCategory(models.Category category) async {
    try {
      _setLoading(true);
      _clearError();

      final updatedCategory = await _categoryRepository.updateCategory(category);
      final index = _categories.indexWhere((c) => c.id == category.id);
      if (index != -1) {
        _categories[index] = updatedCategory;
      }

      AppLogger.info('Updated category: ${updatedCategory.name}');
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to update category', e, stackTrace);
      _setError('Failed to update category. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      _setLoading(true);
      _clearError();

      await _categoryRepository.deleteCategory(categoryId);
      _categories.removeWhere((category) => category.id == categoryId);

      AppLogger.info('Deleted category: $categoryId');
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete category', e, stackTrace);
      _setError('Failed to delete category. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  models.Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  List<models.Category> getCategoriesByIds(List<String> ids) {
    return _categories.where((category) => ids.contains(category.id)).toList();
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}