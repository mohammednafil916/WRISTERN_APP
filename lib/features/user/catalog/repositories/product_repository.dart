import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/user/catalog/models/product_model.dart';

class ProductRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Number of products to fetch in each request.
  static const int pageSize = 10;

  Future<List<ProductModel>> getProducts({required int page}) async {
    // Calculate the starting and ending positions.
    final from = (page - 1) * pageSize;
    final to = from + pageSize - 1;

    final response = await _supabase
        .from('products')
        .select('*, brands(name), categories(name)')
        .order('created_at', ascending: false)
        .range(from, to);

    // Convert Supabase response into ProductModel objects.
    return response.map((product) => ProductModel.fromMap(product)).toList();
  }
}
