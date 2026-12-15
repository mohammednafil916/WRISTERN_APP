import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/orders/viewmodels/order_viewmodel.dart';
import 'package:wristern_app/features/user/orders/widgets/order_card.dart';
import 'package:wristern_app/features/user/orders/widgets/empty_orders.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(orderViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Orders',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
      ),
      body: ordersAsync.when(
        loading: () {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        },
        error: (error, stackTrace) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 50,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Unable to load orders: $error',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(orderViewModelProvider.notifier).refreshOrders();
                    },
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        },
        data: (orders) {
          if (orders.isEmpty) {
            return EmptyOrders(
              onContinueShopping: () {
                context.go('/catalog');
              },
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () {
              return ref.read(orderViewModelProvider.notifier).refreshOrders();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '${orders.length} ${orders.length == 1 ? 'Order' : 'Orders'}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),

                ...orders.map(
                  (order) => OrderCard(
                    order: order,
                    onTap: () {
                      context.push('/order-details', extra: order);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
