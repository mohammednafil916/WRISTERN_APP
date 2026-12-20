import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/shared/orders/models/order_model.dart';
import 'package:wristern_app/features/shared/orders/models/order_item_model.dart';

class OrderRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all orders belonging to the logged-in user.
  Future<List<OrderModel>> getOrders() async {
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('User is not logged in.');
    }

    final response = await _supabase
        .from('orders')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((order) => OrderModel.fromMap(order as Map<String, dynamic>))
        .toList();
  }

  // Get one specific order.
  Future<OrderModel?> getOrderById(String orderId) async {
    final userId = _supabase.auth.currentUser?.id;

    if (userId == null) {
      throw Exception('User is not logged in.');
    }

    final response = await _supabase
        .from('orders')
        .select()
        .eq('id', orderId)
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return OrderModel.fromMap(response);
  }

  // Get all items belonging to a specific order.
  Future<List<OrderItemModel>> getOrderItems(String orderId) async {
    final response = await _supabase
        .from('order_items')
        .select()
        .eq('order_id', orderId)
        .order('created_at', ascending: true);

    return (response as List)
        .map((item) => OrderItemModel.fromMap(item as Map<String, dynamic>))
        .toList();
  }
}
