import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/dashboard/models/dashboard_model.dart';

class DashboardOrderStatus extends StatelessWidget {
  final DashboardModel dashboard;

  const DashboardOrderStatus({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final statuses = [
      _OrderStatusItem(
        title: 'Pending',
        count: dashboard.pendingOrders,
        color: Colors.orange,
      ),
      _OrderStatusItem(
        title: 'Confirmed',
        count: dashboard.confirmedOrders,
        color: Colors.blue,
      ),
      _OrderStatusItem(
        title: 'Shipped',
        count: dashboard.shippedOrders,
        color: Colors.purple,
      ),
      _OrderStatusItem(
        title: 'Delivered',
        count: dashboard.deliveredOrders,
        color: Colors.green,
      ),
      _OrderStatusItem(
        title: 'Cancelled',
        count: dashboard.cancelledOrders,
        color: Colors.red,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Status Overview',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),

          ...statuses.map(
            (status) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Container(
                    height: 9,
                    width: 9,
                    decoration: BoxDecoration(
                      color: status.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      status.title,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Text(
                    status.count.toString(),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderStatusItem {
  final String title;
  final int count;
  final Color color;

  const _OrderStatusItem({
    required this.title,
    required this.count,
    required this.color,
  });
}
