import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/admin/categories/models/admin_category_model.dart';
import 'package:wristern_app/features/admin/categories/repositories/admin_category_repository.dart';

final adminCategoryRepositoryProvider = Provider<AdminCategoryRepository>((
  ref,
) {
  return AdminCategoryRepository();
});

class AdminCategoryViewModel extends AsyncNotifier<List<AdminCategoryModel>> {
  late AdminCategoryRepository _repository;

  @override
  Future<List<AdminCategoryModel>> build() async {
    _repository = ref.read(adminCategoryRepositoryProvider);

    return _repository.getAllCategories();
  }

  // Refresh categories.
  Future<void> refreshCategories() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _repository.getAllCategories());
  }

  // Add category and refresh list.
  Future<void> addCategory({
    required String name,
    required String slug,
    String? parentId,
    required int sortOrder,
  }) async {
    await _repository.addCategory(
      name: name,
      slug: slug,
      parentId: parentId,
      sortOrder: sortOrder,
    );

    await refreshCategories();
  }

  // Update category and refresh list.
  Future<void> updateCategory({
    required String categoryId,
    required String name,
    required String slug,
    String? parentId,
    required int sortOrder,
  }) async {
    await _repository.updateCategory(
      categoryId: categoryId,
      name: name,
      slug: slug,
      parentId: parentId,
      sortOrder: sortOrder,
    );

    await refreshCategories();
  }

  // Delete category and refresh list.
  Future<void> deleteCategory(String categoryId) async {
    await _repository.deleteCategory(categoryId);

    await refreshCategories();
  }
}

final adminCategoryViewModelProvider =
    AsyncNotifierProvider<AdminCategoryViewModel, List<AdminCategoryModel>>(
      AdminCategoryViewModel.new,
    );
