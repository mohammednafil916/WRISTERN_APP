import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/categories/models/admin_category_model.dart';
import 'package:wristern_app/features/admin/categories/viewmodels/admin_category_view_model.dart';
import 'package:wristern_app/features/admin/categories/widgets/admin_category_card.dart';
import 'package:wristern_app/features/admin/categories/widgets/category_empty_state.dart';

class AdminCategoriesScreen extends ConsumerWidget {
  const AdminCategoriesScreen({super.key});

  Future<void> _openCategoryForm(
    BuildContext context,
    AdminCategoryModel? category,
  ) async {
    await context.push(
      '/admin/categories/${category == null ? 'add' : 'edit'}',
      extra: category,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AdminCategoryModel category,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Delete Category?'),
          content: Text(
            'Are you sure you want to delete "${category.name}"?\n\n'
            'Categories containing products or subcategories cannot be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref
          .read(adminCategoryViewModelProvider.notifier)
          .deleteCategory(category.id);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Category deleted successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete category: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(adminCategoryViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            tooltip: 'Refresh categories',
            onPressed: () {
              ref
                  .read(adminCategoryViewModelProvider.notifier)
                  .refreshCategories();
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCategoryForm(context, null),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Add Category'),
      ),
      body: categoriesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 42,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Unable to load categories.',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(adminCategoryViewModelProvider.notifier)
                        .refreshCategories();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return CategoryEmptyState(
              onAddCategory: () => _openCategoryForm(context, null),
            );
          }

          final categoryNames = {
            for (final category in categories) category.id: category.name,
          };

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => ref
                .read(adminCategoryViewModelProvider.notifier)
                .refreshCategories(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              children: [
                Text(
                  '${categories.length} ${categories.length == 1 ? 'Category' : 'Categories'}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                ...categories.map((category) {
                  return AdminCategoryCard(
                    category: category,
                    parentCategoryName: category.parentId == null
                        ? null
                        : categoryNames[category.parentId],
                    onEdit: () => _openCategoryForm(context, category),
                    onDelete: () => _confirmDelete(context, ref, category),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
