import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/user/catalog/viewmodels/product_viewmodel.dart';
import 'package:wristern_app/features/user/cart/models/cart_item_model.dart';
import 'package:wristern_app/features/user/cart/viewmodels/cart_viewmodel.dart';
import 'package:wristern_app/features/user/cart/widgets/cart_icon_button.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _currentImageIndex = 0;

  ProductModel? _latestProduct;
  bool _isLoadingProduct = true;

  // Always use the latest product when available.
  ProductModel get product => _latestProduct ?? widget.product;

  @override
  void initState() {
    super.initState();
    _loadLatestProduct();
  }

  // Fetch the latest product information from Supabase.
  Future<void> _loadLatestProduct() async {
    try {
      final latestProduct = await ref
          .read(productViewModelProvider.notifier)
          .getProductById(widget.product.id);

      if (!mounted) return;

      setState(() {
        _latestProduct = latestProduct;
      });
    } catch (error) {
      // Keep the original product if refreshing fails.
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingProduct = false;
        });
      }
    }
  }

  // Add product to cart.
  Future<void> _addToCart() async {
    try {
      await ref.read(cartViewModelProvider.notifier).addToCart(product);

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);

      messenger.clearSnackBars();

      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
          content: Row(
            children: [
              const Expanded(
                child: Text('Product added to cart successfully!'),
              ),
              TextButton(
                onPressed: () {
                  messenger.hideCurrentSnackBar();
                  context.push('/cart');
                },
                child: const Text(
                  'View Cart',
                  style: TextStyle(color: AppColors.background),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);

      messenger.clearSnackBars();

      final message = error.toString().replaceFirst('Exception: ', '');

      messenger.showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Buy the selected product directly.
  void _buyNow() {
    if (_isLoadingProduct) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait while we check product availability.'),
        ),
      );
      return;
    }

    if (product.stockQty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This product is out of stock.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final item = CartItemModel(
      productId: product.id,
      name: product.name,
      brandName: product.brandName,
      price: product.price,
      quantity: 1,
      imageUrl: product.imageUrls.isNotEmpty ? product.imageUrls.first : null,
      stockQty: product.stockQty,
    );

    context.push('/checkout', extra: item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: const Text(
          'Product Details',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: const [CartIconButton()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image gallery.
            _buildImageGallery(),

            const SizedBox(height: 24),

            Text(
              product.brandName ?? 'Unknown Brand',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              product.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              '₹${product.price.toStringAsFixed(0)}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            _buildStockStatus(),

            const SizedBox(height: 28),

            _buildSectionTitle('Specifications'),

            const SizedBox(height: 16),

            _buildSpecifications(),

            const SizedBox(height: 28),

            _buildSectionTitle('Product Description'),

            const SizedBox(height: 12),

            Text(
              product.description?.isNotEmpty == true
                  ? product.description!
                  : 'No product description available.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 32),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _addToCart,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text('Add to Cart'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: _buyNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text('Buy Now'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Product image gallery.
  Widget _buildImageGallery() {
    return Column(
      children: [
        Container(
          height: 320,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: product.imageUrls.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: PageView.builder(
                    itemCount: product.imageUrls.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentImageIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Image.network(
                        product.imageUrls[index],
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return _imagePlaceholder();
                        },
                      );
                    },
                  ),
                )
              : _imagePlaceholder(),
        ),

        if (product.imageUrls.length > 1) ...[
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(product.imageUrls.length, (index) {
              final isSelected = _currentImageIndex == index;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: isSelected ? 22 : 8,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }

  // Stock availability.
  Widget _buildStockStatus() {
    if (_isLoadingProduct) {
      return const Row(
        children: [
          SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: 10),
          Text(
            'Checking availability...',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      );
    }

    final isAvailable = product.stockQty > 0;

    return Row(
      children: [
        Icon(
          isAvailable ? Icons.check_circle : Icons.cancel,
          color: isAvailable ? AppColors.success : AppColors.error,
          size: 18,
        ),
        const SizedBox(width: 8),
        Text(
          isAvailable
              ? 'In Stock (${product.stockQty} available)'
              : 'Out of Stock',
          style: TextStyle(
            color: isAvailable ? AppColors.success : AppColors.error,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Specifications section.
  Widget _buildSpecifications() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _buildSpecificationRow(
            'Movement',
            product.movementType ?? 'Not specified',
          ),
          const Divider(color: Colors.white12, height: 24),
          _buildSpecificationRow(
            'Case Diameter',
            product.caseDiameterMm != null
                ? '${product.caseDiameterMm} mm'
                : 'Not specified',
          ),
          const Divider(color: Colors.white12, height: 24),
          _buildSpecificationRow(
            'Water Resistance',
            product.waterResistance ?? 'Not specified',
          ),
          const Divider(color: Colors.white12, height: 24),
          _buildSpecificationRow('Reference Number', product.referenceNo),
        ],
      ),
    );
  }

  // Individual specification row.
  Widget _buildSpecificationRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Section heading.
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // Image placeholder.
  Widget _imagePlaceholder() {
    return const Center(
      child: Icon(Icons.watch, size: 65, color: AppColors.secondary),
    );
  }
}
