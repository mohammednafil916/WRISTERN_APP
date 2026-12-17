import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminProductInventory extends StatelessWidget {
  final ProductModel product;

  const AdminProductInventory({super.key, required this.product});

  static const Color _goldColor = Color(0xFFD4AF37);
  static const Color _successColor = Color(0xFF4CAF50);
  static const Color _errorColor = Color(0xFFE57373);
  static const Color _backgroundColor = Color(0xFF121212);

  bool get _isOutOfStock => product.stockQty == 0;

  bool get _isLowStock => product.stockQty > 0 && product.stockQty <= 5;

  String get _stockStatus {
    if (_isOutOfStock) return 'Out of Stock';
    if (_isLowStock) return 'Low Stock';
    return 'In Stock';
  }

  Color get _stockColor {
    if (_isOutOfStock) return _errorColor;
    if (_isLowStock) return Colors.orange;
    return _successColor;
  }

  @override
  Widget build(BuildContext context) {
    return _buildSection(
      title: 'Inventory',
      child: Row(
        children: [
          Expanded(
            child: _buildInventoryItem(
              'Available Quantity',
              '${product.stockQty}',
              Icons.inventory_2_outlined,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildInventoryItem(
              'Stock Status',
              _stockStatus,
              Icons.check_circle_outline,
              valueColor: _stockColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryItem(
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _goldColor, size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
