import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/cart/viewmodels/cart_viewmodel.dart';
import 'package:wristern_app/features/user/cart/widgets/cart_item_card.dart';
import 'package:wristern_app/features/user/cart/widgets/cart_summary.dart';
import 'package:wristern_app/features/user/cart/widgets/empty_cart.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartViewModelProvider);
    final cartViewModel = ref.read(cartViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: cartItems.isEmpty
          ? const EmptyCart()
          : Column(
              children: [
                // Cart items.
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 14);
                    },
                    itemBuilder: (context, index) {
                      return CartItemCard(
                        item: cartItems[index],
                        cartViewModel: cartViewModel,
                      );
                    },
                  ),
                ),

                // Cart summary.
                CartSummary(
                  totalItems: cartViewModel.totalItems,
                  totalPrice: cartViewModel.totalPrice,
                  onCheckout: () {
                    // Checkout functionality will be added later.
                  },
                ),
              ],
            ),
    );
  }
}
