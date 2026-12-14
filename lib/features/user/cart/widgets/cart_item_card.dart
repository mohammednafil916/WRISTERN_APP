import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/cart/models/cart_item_model.dart';
import 'package:wristern_app/features/user/cart/viewmodels/cart_viewmodel.dart';
import 'package:wristern_app/features/user/cart/widgets/quantity_button.dart';

class CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final CartViewModel cartViewModel;
  final VoidCallback onTap;

  const CartItemCard({
    super.key,
    required this.item,
    required this.cartViewModel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            // Product image.
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 110,
                width: 95,
                color: AppColors.background,
                child: item.imageUrl != null
                    ? Image.network(
                        item.imageUrl!,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return _imagePlaceholder();
                        },
                      )
                    : _imagePlaceholder(),
              ),
            ),

            const SizedBox(width: 12),

            // Product details and quantity controls.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.brandName ?? 'Unknown Brand',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    '₹${item.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Quantity controls and remove button.
                  Row(
                    children: [
                      QuantityButton(
                        icon: Icons.remove,
                        onPressed: () {
                          cartViewModel.updateQuantity(
                            item.productId,
                            item.quantity - 1,
                          );
                        },
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${item.quantity}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      QuantityButton(
                        icon: Icons.add,
                        onPressed: () {
                          if (item.quantity < item.stockQty) {
                            cartViewModel.updateQuantity(
                              item.productId,
                              item.quantity + 1,
                            );
                          }
                        },
                      ),

                      const Spacer(),

                      IconButton(
                        onPressed: () {
                          cartViewModel.removeFromCart(item.productId);
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.error,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Product image placeholder.
  Widget _imagePlaceholder() {
    return const Center(
      child: Icon(Icons.watch, size: 35, color: AppColors.secondary),
    );
  }
}
