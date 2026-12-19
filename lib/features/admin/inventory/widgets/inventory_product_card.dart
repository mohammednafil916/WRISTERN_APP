import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/admin/inventory/widgets/stock_status_badge.dart';

class InventoryProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const InventoryProductCard({
    super.key,
    required this.product,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrls.isNotEmpty
        ? product.imageUrls.first
        : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 76,
              height: 76,
              color: AppColors.background,
              child: imageUrl != null
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.watch_outlined,
                          color: AppColors.textSecondary,
                          size: 30,
                        );
                      },
                    )
                  : const Icon(
                      Icons.watch_outlined,
                      color: AppColors.textSecondary,
                      size: 30,
                    ),
            ),
          ),

          const SizedBox(width: 14),

          // Product information and stock controls
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'SKU: ${product.sku}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),

                if (product.brandName != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    product.brandName!,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                StockStatusBadge(stockQty: product.stockQty),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Text(
                      'Available Stock',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),

                    const Spacer(),

                    IconButton(
                      onPressed: product.stockQty > 0 ? onDecrease : null,
                      icon: const Icon(Icons.remove_circle_outline),
                      color: AppColors.primary,
                      disabledColor: AppColors.textSecondary.withValues(
                        alpha: 0.3,
                      ),
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                    ),

                    Text(
                      product.stockQty.toString(),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    IconButton(
                      onPressed: onIncrease,
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppColors.primary,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
