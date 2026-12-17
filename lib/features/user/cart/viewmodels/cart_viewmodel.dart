import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/user/cart/models/cart_item_model.dart';
import 'package:wristern_app/features/user/cart/repositories/cart_repository.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

final cartViewModelProvider =
    NotifierProvider<CartViewModel, List<CartItemModel>>(CartViewModel.new);

class CartViewModel extends Notifier<List<CartItemModel>> {
  late CartRepository _cartRepository;

  @override
  List<CartItemModel> build() {
    _cartRepository = CartRepository();

    return _cartRepository.getCartItems();
  }

  // Add a product to the cart.
  Future<void> addToCart(ProductModel product) async {
    final currentItems = [...state];

    final existingIndex = currentItems.indexWhere(
      (item) => item.productId == product.id,
    );

    if (product.stockQty <= 0) {
      throw Exception('This product is out of stock.');
    }

    if (existingIndex != -1) {
      final existingItem = currentItems[existingIndex];

      if (existingItem.quantity >= product.stockQty) {
        throw Exception('Maximum available stock reached.');
      }

      currentItems[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + 1,
      );
    } else {
      final newItem = CartItemModel(
        productId: product.id,
        name: product.name,
        brandName: product.brandName,
        price: product.price,
        quantity: 1,
        imageUrl: product.imageUrls.isNotEmpty ? product.imageUrls.first : null,
        stockQty: product.stockQty,
      );

      currentItems.add(newItem);
    }

    state = currentItems;

    for (final item in currentItems) {
      await _cartRepository.saveCartItem(item);
    }
  }

  // Remove a product from the cart.
  Future<void> removeFromCart(String productId) async {
    await _cartRepository.removeCartItem(productId);

    state = state.where((item) => item.productId != productId).toList();
  }

  // Update product quantity.
  Future<void> updateQuantity(String productId, int quantity) async {
    final index = state.indexWhere((item) => item.productId == productId);

    if (index == -1) return;

    if (quantity <= 0) {
      await removeFromCart(productId);
      return;
    }

    final item = state[index];

    if (quantity > item.stockQty) {
      throw Exception('Maximum available stock reached.');
    }

    final updatedItem = item.copyWith(quantity: quantity);

    await _cartRepository.saveCartItem(updatedItem);

    final updatedItems = [...state];
    updatedItems[index] = updatedItem;

    state = updatedItems;
  }

  // Calculate total cart quantity.
  int get totalItems {
    return state.fold(0, (total, item) => total + item.quantity);
  }

  // Calculate total cart price.
  double get totalPrice {
    return state.fold(0, (total, item) => total + (item.price * item.quantity));
  }

  // Clear the entire cart.
  Future<void> clearCart() async {
    await _cartRepository.clearCart();
    state = [];
  }
}
