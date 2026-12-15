import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/user/orders/models/order_model.dart';
import 'package:wristern_app/features/user/orders/models/order_item_model.dart';
import 'package:wristern_app/features/user/orders/repositories/order_repository.dart';

// Order Repository Provider.
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

// Order List ViewModel.
final orderViewModelProvider =
    AsyncNotifierProvider<OrderViewModel, List<OrderModel>>(OrderViewModel.new);

class OrderViewModel extends AsyncNotifier<List<OrderModel>> {
  late final OrderRepository _repository;

  @override
  Future<List<OrderModel>> build() async {
    _repository = ref.read(orderRepositoryProvider);
    return _repository.getOrders();
  }

  // Refresh order history.
  Future<void> refreshOrders() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _repository.getOrders());
  }

  // Get one specific order.
  Future<OrderModel?> getOrderById(String orderId) {
    return _repository.getOrderById(orderId);
  }

  // Get products belonging to an order.
  Future<List<OrderItemModel>> getOrderItems(String orderId) {
    return _repository.getOrderItems(orderId);
  }
}
