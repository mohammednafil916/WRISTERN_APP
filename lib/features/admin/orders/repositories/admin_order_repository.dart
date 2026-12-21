import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wristern_app/features/shared/orders/models/order_model.dart';
import 'package:wristern_app/features/shared/orders/models/order_item_model.dart';

class AdminOrderRepository {
  final SupabaseClient _supabase;

  AdminOrderRepository(this._supabase);

  // Fetch all customer orders.
  Future<List<OrderModel>> getOrders() async {
    try {
      final response = await _supabase
          .from('orders')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((order) => OrderModel.fromMap(order as Map<String, dynamic>))
          .toList();
    } catch (error) {
      throw Exception('Failed to load orders: $error');
    }
  }

  // Fetch a specific order by ID.
  Future<OrderModel> getOrderById(String orderId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select()
          .eq('id', orderId)
          .single();

      return OrderModel.fromMap(response);
    } catch (error) {
      throw Exception('Failed to load order details: $error');
    }
  }

  // Fetch products belonging to an order.
  Future<List<OrderItemModel>> getOrderItems(String orderId) async {
    try {
      final response = await _supabase
          .from('order_items')
          .select()
          .eq('order_id', orderId)
          .order('created_at', ascending: true);

      return (response as List)
          .map((item) => OrderItemModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (error) {
      throw Exception('Failed to load order items: $error');
    }
  }

  // Fetch item counts for all orders in a single request.
  Future<Map<String, int>> getOrderItemCounts() async {
    try {
      final response = await _supabase.from('order_items').select('order_id');

      final Map<String, int> itemCounts = {};

      for (final item in response) {
        final orderId = item['order_id'].toString();

        itemCounts[orderId] = (itemCounts[orderId] ?? 0) + 1;
      }

      return itemCounts;
    } catch (error) {
      throw Exception('Failed to load order item counts: $error');
    }
  }

  // Update order status through the secure database function.
  Future<void> updateOrderStatus({
    required String orderId,
    required String newStatus,
  }) async {
    try {
      await _supabase.rpc(
        'admin_update_order_status',
        params: {'p_order_id': orderId, 'p_new_status': newStatus},
      );
    } catch (error) {
      throw Exception('Failed to update order status: $error');
    }
  }
}
