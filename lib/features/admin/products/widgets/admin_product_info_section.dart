import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminProductInfoSection extends StatelessWidget {
  final ProductModel product;

  const AdminProductInfoSection({super.key, required this.product});

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final description = product.description?.trim();

    return Column(
      children: [
        _buildSection(
          title: 'Description',
          child: Text(
            description == null || description.isEmpty
                ? 'No description added.'
                : description,
            style: const TextStyle(
              color: Color(0xFFAAAAAA),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _buildSection(
          title: 'Product Information',
          child: Column(
            children: [
              _buildDetailRow('Created On', _formatDate(product.createdAt)),
              const SizedBox(height: 12),
              _buildDetailRow('Last Updated', _formatDate(product.updatedAt)),
            ],
          ),
        ),
      ],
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

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 13),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
