import 'package:hive_flutter/hive_flutter.dart';
import 'package:wristern_app/features/user/cart/models/cart_item_model.dart';

class CartRepository {
  // Access the existing guest cart box.
  final Box _cartBox = Hive.box('guest_cart_box');

  // Get all cart items.
  List<CartItemModel> getCartItems() {
    return _cartBox.values.map((item) {
      return CartItemModel.fromMap(Map<String, dynamic>.from(item));
    }).toList();
  }

  // Add or save a cart item.
  Future<void> saveCartItem(CartItemModel item) async {
    await _cartBox.put(item.productId, item.toMap());
  }

  // Remove a cart item.
  Future<void> removeCartItem(String productId) async {
    await _cartBox.delete(productId);
  }

  // Clear all cart items.
  Future<void> clearCart() async {
    await _cartBox.clear();
  }
}
