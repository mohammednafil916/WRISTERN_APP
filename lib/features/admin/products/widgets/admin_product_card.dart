import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminProductCard extends StatelessWidget {
  final ProductModel product;

  const AdminProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final hasImage = product.imageUrls.isNotEmpty;
    final hasReference = product.referenceNo.trim().isNotEmpty;

    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.push('/admin/products/details', extra: product);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 90,
                  height: 100,
                  child: hasImage
                      ? Image.network(
                          product.imageUrls.first,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _imagePlaceholder();
                          },
                        )
                      : _imagePlaceholder(),
                ),
              ),

              const SizedBox(width: 16),

              // Product information
              Expanded(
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

                    const SizedBox(height: 8),

                    // Automatic SKU
                    Text(
                      'SKU: ${product.sku}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    // Optional manufacturer reference
                    if (hasReference) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Manufacturer Ref: ${product.referenceNo}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],

                    const SizedBox(height: 10),

                    Text(
                      'Brand: ${product.brandName ?? 'N/A'}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Category: ${product.categoryName ?? 'N/A'}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.background,
      alignment: Alignment.center,
      child: const Icon(
        Icons.watch_outlined,
        color: AppColors.textSecondary,
        size: 36,
      ),
    );
  }
}
