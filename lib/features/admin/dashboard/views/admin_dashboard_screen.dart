import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:wristern_app/features/admin/dashboard/widgets/dashboard_stat_card.dart';
import 'package:wristern_app/features/admin/dashboard/widgets/dashboard_order_status.dart';
import 'package:wristern_app/features/admin/dashboard/widgets/dashboard_low_stock.dart';
import 'package:wristern_app/features/admin/dashboard/widgets/dashboard_recent_orders.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: dashboardState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 42),
                const SizedBox(height: 12),
                const Text(
                  'Unable to load dashboard data.',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(dashboardViewModelProvider.notifier)
                        .refreshDashboard();
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (dashboard) {
          return RefreshIndicator(
            onRefresh: () {
              return ref
                  .read(dashboardViewModelProvider.notifier)
                  .refreshDashboard();
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableWidth = constraints.maxWidth - 48;

                final isWide = availableWidth >= 1050;
                final crossAxisCount = availableWidth >= 700 ? 2 : 1;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dashboard Overview',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Monitor your WRISTERN store performance.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Statistics cards.
                      GridView.count(
                        crossAxisCount: crossAxisCount,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        mainAxisExtent: 112,
                        children: [
                          DashboardStatCard(
                            title: 'Total Products',
                            value: dashboard.totalProducts.toString(),
                            icon: Icons.watch_outlined,
                          ),
                          DashboardStatCard(
                            title: 'Total Orders',
                            value: dashboard.totalOrders.toString(),
                            icon: Icons.shopping_bag_outlined,
                          ),
                          DashboardStatCard(
                            title: 'Delivered Revenue',
                            value:
                                '₹${dashboard.totalRevenue.toStringAsFixed(2)}',
                            icon: Icons.currency_rupee,
                            iconColor: Colors.green,
                          ),
                          DashboardStatCard(
                            title: 'Low Stock Products',
                            value: dashboard.lowStockProducts.toString(),
                            icon: Icons.warning_amber_outlined,
                            iconColor: Colors.orange,
                          ),
                          DashboardStatCard(
                            title: 'Total Brands',
                            value: dashboard.totalBrands.toString(),
                            icon: Icons.branding_watermark_outlined,
                          ),
                          DashboardStatCard(
                            title: 'Total Categories',
                            value: dashboard.totalCategories.toString(),
                            icon: Icons.category_outlined,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Order status and recent orders.
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: DashboardOrderStatus(dashboard: dashboard),
                            ),
                            const SizedBox(width: 16),
                            const Expanded(child: DashboardRecentOrders()),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DashboardOrderStatus(dashboard: dashboard),
                            const SizedBox(height: 16),
                            const DashboardRecentOrders(),
                          ],
                        ),

                      const SizedBox(height: 24),

                      // Low stock products.
                      const DashboardLowStock(),

                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
