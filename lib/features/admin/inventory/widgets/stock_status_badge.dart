import 'package:material_ui/material_ui.dart';

class StockStatusBadge extends StatelessWidget {
  final int stockQty;

  const StockStatusBadge({super.key, required this.stockQty});

  @override
  Widget build(BuildContext context) {
    late String label;
    late Color color;

    if (stockQty == 0) {
      label = 'Out of Stock';
      color = Colors.red;
    } else if (stockQty <= 5) {
      label = 'Low Stock';
      color = Colors.orange;
    } else {
      label = 'In Stock';
      color = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
