import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/category.dart';
import '../../providers/categories_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../widgets/categories/category_list_item.dart';
import '../../widgets/categories/category_form_dialog.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCategories();
    });
  }

  Future<void> _loadCategories() async {
    final categoriesProvider = context.read<CategoriesProvider>();
    await categoriesProvider.loadCategories();
  }

  Future<void> _refreshCategories() async {
    final categoriesProvider = context.read<CategoriesProvider>();
    await categoriesProvider.loadCategories();
  }

  void _showCreateCategoryDialog() async {
    final result = await showDialog<Category>(
      context: context,
      builder: (context) => const CategoryFormDialog(),
    );

    if (result != null && mounted) {
      await context.read<CategoriesProvider>().createCategory(result);
    }
  }

  void _showEditCategoryDialog(Category category) async {
    final result = await showDialog<Category>(
      context: context,
      builder: (context) => CategoryFormDialog(category: category),
    );

    if (result != null && mounted) {
      await context.read<CategoriesProvider>().updateCategory(result);
    }
  }

  void _deleteCategory(Category category) async {
    final confirmed = await _showDeleteConfirmation(category);
    if (confirmed == true && mounted) {
      await context.read<CategoriesProvider>().deleteCategory(category.id);
    }
  }

  Future<bool?> _showDeleteConfirmation(Category category) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${category.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: Consumer<CategoriesProvider>(
                builder: (context, categoriesProvider, child) {
                  if (categoriesProvider.isLoading && !categoriesProvider.hasCategories) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (categoriesProvider.error != null) {
                    return _buildErrorState(categoriesProvider.error!);
                  }

                  if (categoriesProvider.categories.isEmpty) {
                    return _buildEmptyState();
                  }

                  return _buildCategoriesList(categoriesProvider);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateCategoryDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Categories',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Consumer<CategoriesProvider>(
                builder: (context, categoriesProvider, child) {
                  final count = categoriesProvider.categories.length;
                  return Text(
                    '$count ${count == 1 ? 'category' : 'categories'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  );
                },
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: _refreshCategories,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesList(CategoriesProvider categoriesProvider) {
    return RefreshIndicator(
      onRefresh: _refreshCategories,
      child: ListView.builder(
        padding: const EdgeInsets.only(
          bottom: AppConstants.largePadding + 80, // Space for FAB
        ),
        itemCount: categoriesProvider.categories.length,
        itemBuilder: (context, index) {
          final category = categoriesProvider.categories[index];
          return CategoryListItem(
            category: category,
            onTap: () => _showEditCategoryDialog(category),
            onDelete: () => _deleteCategory(category),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.category_outlined,
                size: 60,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: AppConstants.largePadding),

            Text(
              'No categories yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: AppConstants.smallPadding),

            Text(
              'Create categories to organize your ideas and make them easier to find.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppConstants.largePadding),

            ElevatedButton.icon(
              onPressed: _showCreateCategoryDialog,
              icon: const Icon(Icons.add),
              label: const Text('Create Your First Category'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.largePadding),
            ElevatedButton.icon(
              onPressed: _loadCategories,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}