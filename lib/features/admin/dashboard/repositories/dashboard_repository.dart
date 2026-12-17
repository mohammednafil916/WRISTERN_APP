import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/admin/dashboard/models/dashboard_model.dart';

class DashboardRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<DashboardModel> getDashboardData() async {
    // Fetch total products.
    final productsResponse = await _supabase.from('products').select('id');

    // Fetch total orders.
    final ordersResponse = await _supabase
        .from('orders')
        .select('id, status, total_amount');

    // Fetch total brands.
    final brandsResponse = await _supabase.from('brands').select('id');

    // Fetch total categories.
    final categoriesResponse = await _supabase.from('categories').select('id');

    // Calculate low-stock products.
    final lowStockResponse = await _supabase
        .from('products')
        .select('id')
        .lte('stock_qty', 5);

    final orders = ordersResponse as List<dynamic>;

    int pendingOrders = 0;
    int confirmedOrders = 0;
    int shippedOrders = 0;
    int deliveredOrders = 0;
    int cancelledOrders = 0;

    double totalRevenue = 0;

    // Calculate order statistics and delivered revenue.
    for (final order in orders) {
      final status = order['status'] as String;

      switch (status) {
        case 'pending':
          pendingOrders++;
          break;
        case 'confirmed':
          confirmedOrders++;
          break;
        case 'shipped':
          shippedOrders++;
          break;
        case 'delivered':
          deliveredOrders++;
          totalRevenue += (order['total_amount'] as num).toDouble();
          break;
        case 'cancelled':
          cancelledOrders++;
          break;
      }
    }

    return DashboardModel(
      totalProducts: productsResponse.length,
      totalOrders: orders.length,
      totalBrands: brandsResponse.length,
      totalCategories: categoriesResponse.length,
      lowStockProducts: lowStockResponse.length,
      totalRevenue: totalRevenue,
      pendingOrders: pendingOrders,
      confirmedOrders: confirmedOrders,
      shippedOrders: shippedOrders,
      deliveredOrders: deliveredOrders,
      cancelledOrders: cancelledOrders,
    );
  }
}
