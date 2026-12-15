import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/user/cart/models/cart_item_model.dart';

class CheckoutRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> placeCodOrder({
    required String addressId,
    required List<CartItemModel> items,
  }) async {
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('User is not logged in.');
    }

    if (items.isEmpty) {
      throw Exception('Your cart is empty.');
    }

    final response = await _supabase.rpc(
      'place_cod_order',
      params: {
        'p_address_id': addressId,
        'p_items': items
            .map(
              (item) => {
                'product_id': item.productId,
                'quantity': item.quantity,
              },
            )
            .toList(),
      },
    );

    return response.toString();
  }
}
