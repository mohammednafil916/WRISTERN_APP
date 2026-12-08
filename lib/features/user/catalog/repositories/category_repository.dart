import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/user/catalog/models/category_model.dart';

class CategoryRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<CategoryModel>> getCategories() async {
    final response = await _supabase
        .from('categories')
        .select()
        .order('sort_order', ascending: true);

    return response.map((category) => CategoryModel.fromMap(category)).toList();
  }
}
