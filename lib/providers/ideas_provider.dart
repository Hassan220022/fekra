import 'package:flutter/foundation.dart';
import '../models/idea.dart';
import '../repositories/idea_repository.dart';
import '../utils/logger.dart';

class IdeasProvider extends ChangeNotifier {
  final IdeaRepository _ideaRepository;

  List<Idea> _ideas = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  String _searchQuery = '';
  List<String> _selectedCategories = [];
  bool _hasMoreData = true;
  int _currentPage = 0;
  static const int _pageSize = 20;

  IdeasProvider(this._ideaRepository);

  // Getters
  List<Idea> get ideas => _filteredIdeas;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  bool get hasIdeas => _ideas.isNotEmpty;
  bool get hasMoreData => _hasMoreData;
  String get searchQuery => _searchQuery;
  List<String> get selectedCategories => _selectedCategories;

  List<Idea> get _filteredIdeas {
    var filtered = _ideas;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((idea) =>
        idea.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        idea.transcript.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        idea.summary.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    // Filter by categories
    if (_selectedCategories.isNotEmpty) {
      filtered = filtered.where((idea) =>
        idea.categoryIds.any((categoryId) => _selectedCategories.contains(categoryId))
      ).toList();
    }

    return filtered;
  }

  // Methods
  Future<void> loadIdeas({bool refresh = false}) async {
    try {
      if (refresh) {
        _currentPage = 0;
        _hasMoreData = true;
        _ideas.clear();
      }

      _setLoading(true);
      _clearError();

      AppLogger.info('Loading ideas (page: $_currentPage)...');
      final newIdeas = await _ideaRepository.getIdeasPaginated(
        page: _currentPage,
        limit: _pageSize,
      );

      if (refresh) {
        _ideas = newIdeas;
      } else {
        _ideas.addAll(newIdeas);
      }

      _hasMoreData = newIdeas.length == _pageSize;
      _currentPage++;

      AppLogger.info('Loaded ${newIdeas.length} ideas (total: ${_ideas.length})');
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load ideas', e, stackTrace);
      _setError('Failed to load ideas. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMoreIdeas() async {
    if (_isLoadingMore || !_hasMoreData) return;

    try {
      _isLoadingMore = true;
      notifyListeners();

      AppLogger.info('Loading more ideas (page: $_currentPage)...');
      final newIdeas = await _ideaRepository.getIdeasPaginated(
        page: _currentPage,
        limit: _pageSize,
      );

      _ideas.addAll(newIdeas);
      _hasMoreData = newIdeas.length == _pageSize;
      _currentPage++;

      AppLogger.info('Loaded ${newIdeas.length} more ideas (total: ${_ideas.length})');
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load more ideas', e, stackTrace);
      _setError('Failed to load more ideas. Please try again.');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> refreshIdeas() async {
    await loadIdeas(refresh: true);
  }

  Future<void> deleteIdea(String ideaId) async {
    try {
      _setLoading(true);
      _clearError();

      await _ideaRepository.deleteIdea(ideaId);
      _ideas.removeWhere((idea) => idea.id == ideaId);

      AppLogger.info('Deleted idea: $ideaId');
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete idea', e, stackTrace);
      _setError('Failed to delete idea. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addIdea(Idea idea) async {
    try {
      _setLoading(true);
      _clearError();

      AppLogger.info('Adding new idea: ${idea.title}');

      // Save to database first
      final savedIdea = await _ideaRepository.saveIdea(idea);

      // Add to local list
      _ideas.insert(0, savedIdea); // Add to beginning for newest first

      AppLogger.info('Added idea successfully: ${savedIdea.id}');
      notifyListeners();
    } catch (e, stackTrace) {
      AppLogger.error('Failed to add idea', e, stackTrace);
      _setError('Failed to save idea. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  void updateIdea(Idea updatedIdea) {
    final index = _ideas.indexWhere((idea) => idea.id == updatedIdea.id);
    if (index != -1) {
      _ideas[index] = updatedIdea;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategories(List<String> categories) {
    _selectedCategories = categories;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategories = [];
    notifyListeners();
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