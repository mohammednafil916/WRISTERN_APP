import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminProductSummary extends StatelessWidget {
  final ProductModel product;

  const AdminProductSummary({super.key, required this.product});

  static const Color _goldColor = Color(0xFFD4AF37);
  static const Color _secondaryTextColor = Color(0xFFAAAAAA);
  static const Color _successColor = Color(0xFF4CAF50);
  static const Color _errorColor = Color(0xFFE57373);

  bool get _isOutOfStock => product.stockQty == 0;

  bool get _isLowStock => product.stockQty > 0 && product.stockQty <= 5;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.brandName ?? 'Unknown Brand',
          style: const TextStyle(
            color: _goldColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 18),
        _buildInfoLine('SKU', product.sku),
        if (product.referenceNo.trim().isNotEmpty)
          _buildInfoLine('Manufacturer Reference', product.referenceNo),
        _buildInfoLine('Category', product.categoryName ?? 'Unknown Category'),
        const SizedBox(height: 20),
        Text(
          '₹${product.price.toStringAsFixed(2)}',
          style: const TextStyle(
            color: _goldColor,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        _buildStockBadge(),
      ],
    );
  }

  Widget _buildInfoLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 155,
            child: Text(
              label,
              style: const TextStyle(color: _secondaryTextColor, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockBadge() {
    final Color statusColor;
    final String statusText;

    if (_isOutOfStock) {
      statusColor = _errorColor;
      statusText = 'Out of Stock';
    } else if (_isLowStock) {
      statusColor = Colors.orange;
      statusText = 'Low Stock';
    } else {
      statusColor = _successColor;
      statusText = 'In Stock';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: statusColor,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
