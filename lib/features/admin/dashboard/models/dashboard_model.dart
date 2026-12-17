class DashboardModel {
  final int totalProducts;
  final int totalOrders;
  final int totalBrands;
  final int totalCategories;
  final int lowStockProducts;
  final double totalRevenue;
  final int pendingOrders;
  final int confirmedOrders;
  final int shippedOrders;
  final int deliveredOrders;
  final int cancelledOrders;

  const DashboardModel({
    required this.totalProducts,
    required this.totalOrders,
    required this.totalBrands,
    required this.totalCategories,
    required this.lowStockProducts,
    required this.totalRevenue,
    required this.pendingOrders,
    required this.confirmedOrders,
    required this.shippedOrders,
    required this.deliveredOrders,
    required this.cancelledOrders,
  });
}
