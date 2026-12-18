import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/admin/products/viewmodels/admin_product_viewmodel.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_image_gallery.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_summary.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_inventory.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_specifications.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_info_section.dart';

class AdminProductDetailsScreen extends ConsumerWidget {
  final ProductModel product;

  const AdminProductDetailsScreen({super.key, required this.product});

  static const Color _backgroundColor = Color(0xFF121212);
  static const Color _goldColor = Color(0xFFD4AF37);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsState = ref.watch(adminProductViewModelProvider);

    // Get the latest version of this product.
    final currentProduct = productsState.when(
      data: (products) {
        for (final item in products) {
          if (item.id == product.id) {
            return item;
          }
        }

        return product;
      },
      loading: () => product,
      error: (_, _) => product,
    );

    return Container(
      color: _backgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            // Scrollable product details.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context),
                        const SizedBox(height: 24),
                        _buildProductOverview(currentProduct),
                        const SizedBox(height: 24),
                        AdminProductInventory(product: currentProduct),
                        const SizedBox(height: 20),
                        AdminProductSpecifications(product: currentProduct),
                        const SizedBox(height: 20),
                        AdminProductInfoSection(product: currentProduct),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Fixed bottom Edit Product button.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFF1E1E1E),
                border: Border(top: BorderSide(color: Color(0xFF333333))),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.push(
                          '/admin/products/edit',
                          extra: currentProduct,
                        );
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text(
                        'Edit Product',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _goldColor,
                        side: const BorderSide(color: _goldColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'Product Details',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductOverview(ProductModel currentProduct) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 750) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: AdminProductImageGallery(
                  imageUrls: currentProduct.imageUrls,
                ),
              ),
              const SizedBox(width: 28),
              Expanded(
                flex: 5,
                child: AdminProductSummary(product: currentProduct),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminProductImageGallery(imageUrls: currentProduct.imageUrls),
            const SizedBox(height: 24),
            AdminProductSummary(product: currentProduct),
          ],
        );
      },
    );
  }
}
