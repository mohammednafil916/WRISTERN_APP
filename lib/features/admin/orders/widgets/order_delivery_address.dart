import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/orders/models/order_model.dart';

class OrderDeliveryAddress extends StatelessWidget {
  final OrderModel order;

  const OrderDeliveryAddress({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final address = [
      order.addressLine1,
      order.addressLine2,
      order.landmark,
      order.city,
      order.state,
      order.postalCode,
      order.country,
    ].where((value) => value != null && value.trim().isNotEmpty).join(', ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.location_on_outlined,
          color: AppColors.textSecondary,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            address.isEmpty ? 'Address not available' : address,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}
