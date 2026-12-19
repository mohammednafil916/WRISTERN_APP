import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/admin/categories/models/admin_category_model.dart';

class AdminCategoryRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const Duration requestTimeout = Duration(seconds: 15);

  // Fetch all categories in display order.
  Future<List<AdminCategoryModel>> getAllCategories() async {
    final response = await _supabase
        .from('categories')
        .select()
        .order('sort_order', ascending: true)
        .order('name', ascending: true)
        .timeout(requestTimeout);

    return response
        .map((category) => AdminCategoryModel.fromMap(category))
        .toList();
  }

  // Add a new category.
  Future<void> addCategory({
    required String name,
    required String slug,
    String? parentId,
    required int sortOrder,
  }) async {
    await _supabase
        .from('categories')
        .insert({
          'name': name.trim(),
          'slug': slug.trim().toLowerCase(),
          'parent_id': parentId,
          'sort_order': sortOrder,
        })
        .timeout(requestTimeout);
  }

  // Update an existing category.
  Future<void> updateCategory({
    required String categoryId,
    required String name,
    required String slug,
    String? parentId,
    required int sortOrder,
  }) async {
    await _supabase
        .from('categories')
        .update({
          'name': name.trim(),
          'slug': slug.trim().toLowerCase(),
          'parent_id': parentId,
          'sort_order': sortOrder,
        })
        .eq('id', categoryId)
        .timeout(requestTimeout);
  }

  // Delete a category.
  Future<void> deleteCategory(String categoryId) async {
    // Prevent deletion if products still use this category.
    final products = await _supabase
        .from('products')
        .select('id')
        .eq('category_id', categoryId)
        .limit(1)
        .timeout(requestTimeout);

    if (products.isNotEmpty) {
      throw Exception(
        'This category contains products. Move or remove those products before deleting it.',
      );
    }

    // Prevent deletion if subcategories depend on it.
    final children = await _supabase
        .from('categories')
        .select('id')
        .eq('parent_id', categoryId)
        .limit(1)
        .timeout(requestTimeout);

    if (children.isNotEmpty) {
      throw Exception(
        'This category contains subcategories. Remove or reassign them before deleting it.',
      );
    }

    await _supabase
        .from('categories')
        .delete()
        .eq('id', categoryId)
        .timeout(requestTimeout);
  }
}
