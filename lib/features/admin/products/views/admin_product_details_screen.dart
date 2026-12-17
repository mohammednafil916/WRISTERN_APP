import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_image_gallery.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_summary.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_inventory.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_specifications.dart';
import 'package:wristern_app/features/admin/products/widgets/admin_product_info_section.dart';

class AdminProductDetailsScreen extends StatelessWidget {
  final ProductModel product;

  const AdminProductDetailsScreen({super.key, required this.product});

  static const Color _backgroundColor = Color(0xFF121212);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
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
                  _buildProductOverview(),
                  const SizedBox(height: 24),
                  AdminProductInventory(product: product),
                  const SizedBox(height: 20),
                  AdminProductSpecifications(product: product),
                  const SizedBox(height: 20),
                  AdminProductInfoSection(product: product),
                ],
              ),
            ),
          ),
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

  Widget _buildProductOverview() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 750) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: AdminProductImageGallery(imageUrls: product.imageUrls),
              ),
              const SizedBox(width: 28),
              Expanded(flex: 5, child: AdminProductSummary(product: product)),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminProductImageGallery(imageUrls: product.imageUrls),
            const SizedBox(height: 24),
            AdminProductSummary(product: product),
          ],
        );
      },
    );
  }
}
