import 'package:material_ui/material_ui.dart';

import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/orders/models/order_model.dart';

class OrderCustomerDetails extends StatelessWidget {
  final OrderModel order;

  const OrderCustomerDetails({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _DetailRow(
          icon: Icons.person_outline,
          label: 'Customer Name',
          value: order.fullName,
        ),
        const SizedBox(height: 14),
        _DetailRow(
          icon: Icons.phone_outlined,
          label: 'Phone Number',
          value: order.phone,
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 19),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value.isEmpty ? 'Not available' : value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
