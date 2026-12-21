import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';

class OrderStatusActions extends StatelessWidget {
  final String status;
  final ValueChanged<String> onStatusUpdate;
  final bool isLoading;

  const OrderStatusActions({
    super.key,
    required this.status,
    required this.onStatusUpdate,
    this.isLoading = false,
  });

  List<String> get _availableActions {
    switch (status.toLowerCase()) {
      case 'pending':
        return ['confirmed', 'cancelled'];
      case 'confirmed':
        return ['shipped', 'cancelled'];
      case 'shipped':
        return ['delivered'];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final actions = _availableActions;

    if (actions.isEmpty) {
      return const Text(
        'No further status updates available.',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: actions.map((action) {
        final isCancel = action == 'cancelled';

        return OutlinedButton(
          onPressed: isLoading ? null : () => onStatusUpdate(action),
          style: OutlinedButton.styleFrom(
            foregroundColor: isCancel ? AppColors.error : AppColors.primary,
            side: BorderSide(
              color: isCancel ? AppColors.error : AppColors.primary,
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(action[0].toUpperCase() + action.substring(1)),
        );
      }).toList(),
    );
  }
}
