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
  static const Color _redColor = Color(0xFFE53935);
  static const Color _surfaceColor = Color(0xFF1E1E1E);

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

            // Fixed bottom action buttons.
            _buildBottomActions(context, ref, currentProduct),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BOTTOM ACTION BUTTONS
  // --------------------------------------------------

  Widget _buildBottomActions(
    BuildContext context,
    WidgetRef ref,
    ProductModel currentProduct,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: _surfaceColor,
        border: Border(top: BorderSide(color: Color(0xFF333333))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Row(
            children: [
              // EDIT PRODUCT BUTTON
              Expanded(
                child: SizedBox(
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

              const SizedBox(width: 12),

              // DELETE PRODUCT BUTTON
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _confirmDelete(context, ref, currentProduct);
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text(
                      'Delete Product',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _redColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // DELETE CONFIRMATION DIALOG
  // --------------------------------------------------

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ProductModel currentProduct,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF383838)),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFE53935),
                  size: 30,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Delete Product?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Are you sure you want to remove this product?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFAAAAAA),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  currentProduct.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop(false);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFD4AF37),
                        side: const BorderSide(color: Color(0xFFD4AF37)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop(true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (shouldDelete != true || !context.mounted) return;

    try {
      await ref
          .read(adminProductViewModelProvider.notifier)
          .deleteProduct(currentProduct.id);

      if (!context.mounted) return;

      context.pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product deleted successfully.'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete product: $error'),
          backgroundColor: const Color(0xFFE53935),
        ),
      );
    }
  }

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            context.pop();
          },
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

  // --------------------------------------------------
  // PRODUCT OVERVIEW
  // --------------------------------------------------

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
