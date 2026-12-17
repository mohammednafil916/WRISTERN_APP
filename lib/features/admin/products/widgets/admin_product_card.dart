import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminProductCard extends StatelessWidget {
  final ProductModel product;

  const AdminProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Reference: ${product.referenceNo}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Brand: ${product.brandName ?? 'N/A'}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Category: ${product.categoryName ?? 'N/A'}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '₹${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  'Stock: ${product.stockQty}',
                  style: TextStyle(
                    color: product.stockQty <= 5
                        ? AppColors.error
                        : AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
