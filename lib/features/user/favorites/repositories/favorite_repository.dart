import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class FavoriteRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  String get _userId {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return user.id;
  }

  // Get all favorite product IDs of the logged-in user.
  Future<List<String>> getFavoriteProductIds() async {
    final response = await _supabase
        .from('user_favorites')
        .select('product_id')
        .eq('user_id', _userId);

    return response.map((item) => item['product_id'] as String).toList();
  }

  // Get all favorite products of the logged-in user.
  Future<List<ProductModel>> getFavoriteProducts() async {
    final response = await _supabase
        .from('user_favorites')
        .select('products(*)')
        .eq('user_id', _userId)
        .order('created_at', ascending: false);

    return response.map((item) {
      final product = item['products'] as Map<String, dynamic>;

      return ProductModel.fromMap(product);
    }).toList();
  }

  // Add a product to favorites.
  Future<void> addFavorite(String productId) async {
    await _supabase.from('user_favorites').insert({
      'user_id': _userId,
      'product_id': productId,
    });
  }

  // Remove a product from favorites.
  Future<void> removeFavorite(String productId) async {
    await _supabase
        .from('user_favorites')
        .delete()
        .eq('user_id', _userId)
        .eq('product_id', productId);
  }
}
