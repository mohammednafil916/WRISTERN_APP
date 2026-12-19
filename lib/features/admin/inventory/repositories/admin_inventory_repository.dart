import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminInventoryRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Fetch all products for inventory management.
  Future<List<ProductModel>> getInventoryProducts() async {
    try {
      final response = await _supabase
          .from('products')
          .select('*, brands(name), categories(name)')
          .order('created_at', ascending: false);

      return (response as List)
          .map(
            (product) => ProductModel.fromMap(product as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception('Failed to load inventory: $e');
    }
  }

  // Adjust product stock using the secure Supabase RPC.
  Future<int> adjustStock({
    required String productId,
    required int quantityChange,
  }) async {
    try {
      if (quantityChange == 0) {
        throw Exception('Stock adjustment cannot be zero.');
      }

      final response = await _supabase.rpc(
        'admin_adjust_product_stock',
        params: {
          'p_product_id': productId,
          'p_quantity_change': quantityChange,
        },
      );

      return (response as num).toInt();
    } catch (e) {
      throw Exception('Failed to adjust stock: $e');
    }
  }
}
