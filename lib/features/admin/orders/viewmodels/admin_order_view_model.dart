import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/admin/dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:wristern_app/features/admin/orders/repositories/admin_order_repository.dart';
import 'package:wristern_app/features/shared/orders/models/order_model.dart';
import 'package:wristern_app/features/shared/orders/models/order_item_model.dart';

// Repository provider.
final adminOrderRepositoryProvider = Provider<AdminOrderRepository>((ref) {
  return AdminOrderRepository(Supabase.instance.client);
});

// Admin orders ViewModel provider.
final adminOrderViewModelProvider =
    AsyncNotifierProvider<AdminOrderViewModel, List<OrderModel>>(
      AdminOrderViewModel.new,
    );

class AdminOrderViewModel extends AsyncNotifier<List<OrderModel>> {
  late final AdminOrderRepository _repository;

  // Stores the number of product entries in each order.
  Map<String, int> itemCounts = {};

  @override
  Future<List<OrderModel>> build() async {
    _repository = ref.watch(adminOrderRepositoryProvider);

    final orders = await _repository.getOrders();
    itemCounts = await _repository.getOrderItemCounts();

    return orders;
  }

  // Refresh all orders and item counts.
  Future<void> refreshOrders() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final orders = await _repository.getOrders();
      itemCounts = await _repository.getOrderItemCounts();

      return orders;
    });
  }

  // Fetch a specific order.
  Future<OrderModel> getOrderById(String orderId) {
    return _repository.getOrderById(orderId);
  }

  // Fetch products belonging to an order.
  Future<List<OrderItemModel>> getOrderItems(String orderId) {
    return _repository.getOrderItems(orderId);
  }

  // Update order status.
  Future<void> updateOrderStatus({
    required String orderId,
    required String newStatus,
  }) async {
    await _repository.updateOrderStatus(orderId: orderId, newStatus: newStatus);

    // Refresh orders.
    await refreshOrders();

    // Refresh dashboard statistics.
    await ref.read(dashboardViewModelProvider.notifier).refreshDashboard();
  }
}
