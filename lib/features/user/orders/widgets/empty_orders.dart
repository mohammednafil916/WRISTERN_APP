import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';

class EmptyOrders extends StatelessWidget {
  final VoidCallback onContinueShopping;

  const EmptyOrders({super.key, required this.onContinueShopping});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 75,
              color: AppColors.textSecondary.withValues(alpha: 0.6),
            ),

            const SizedBox(height: 20),

            const Text(
              'No Orders Yet',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'You haven\'t placed any orders yet. '
              'Explore our collection and find your perfect watch.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: onContinueShopping,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
              ),
              child: const Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }
}
