import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/orders/viewmodels/admin_order_view_model.dart';
import 'package:wristern_app/features/admin/orders/widgets/admin_order_card.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_status_filter.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_empty_state.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_status_count.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_summary_card.dart';

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(adminOrderViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () =>
            ref.read(adminOrderViewModelProvider.notifier).refreshOrders(),
        child: ordersState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, stackTrace) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 180),
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Unable to load orders.',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () {
                    ref.invalidate(adminOrderViewModelProvider);
                  },
                  child: const Text(
                    'Try Again',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
          data: (orders) {
            int countStatus(String status) =>
                orders.where((order) => order.status == status).length;

            final filteredOrders = orders.where((order) {
              final query = _searchQuery.toLowerCase();

              final matchesSearch =
                  order.fullName.toLowerCase().contains(query) ||
                  order.id.toLowerCase().contains(query);

              final matchesFilter =
                  _selectedFilter == 'All' ||
                  order.status.toLowerCase() == _selectedFilter.toLowerCase();

              return matchesSearch && matchesFilter;
            }).toList();

            final itemCounts = ref
                .read(adminOrderViewModelProvider.notifier)
                .itemCounts;

            return LayoutBuilder(
              builder: (context, constraints) {
                final availableWidth = constraints.maxWidth - 40;

                final crossAxisCount = availableWidth >= 1000
                    ? 4
                    : availableWidth >= 550
                    ? 2
                    : 1;

                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'Order Management',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Manage and track customer orders.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Order summary.
                    GridView.count(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisExtent: 116,
                      children: [
                        OrderSummaryCard(
                          title: 'Total Orders',
                          count: orders.length,
                          icon: Icons.receipt_long_outlined,
                          color: AppColors.primary,
                        ),
                        OrderSummaryCard(
                          title: 'Pending',
                          count: countStatus('pending'),
                          icon: Icons.pending_actions_outlined,
                          color: Colors.orange,
                        ),
                        OrderSummaryCard(
                          title: 'Confirmed',
                          count: countStatus('confirmed'),
                          icon: Icons.check_circle_outline,
                          color: Colors.blue,
                        ),
                        OrderSummaryCard(
                          title: 'Shipped',
                          count: countStatus('shipped'),
                          icon: Icons.local_shipping_outlined,
                          color: Colors.purple,
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Customer Orders',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    OrderStatusFilter(
                      selectedFilter: _selectedFilter,
                      onSearchChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      onFilterChanged: (value) {
                        setState(() => _selectedFilter = value);
                      },
                    ),

                    const SizedBox(height: 20),

                    Text(
                      '${filteredOrders.length} orders found',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (filteredOrders.isEmpty)
                      OrderEmptyState(
                        title: orders.isEmpty
                            ? 'No Orders Available'
                            : 'No Matching Orders',
                        message: orders.isEmpty
                            ? 'Customer orders will appear here.'
                            : 'Try changing your search or status filter.',
                      )
                    else
                      ...filteredOrders.map(
                        (order) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AdminOrderCard(
                            order: order,
                            itemCount: itemCounts[order.id] ?? 0,
                            onTap: () {
                              context.push(
                                '/admin/orders/details',
                                extra: order.id,
                              );
                            },
                          ),
                        ),
                      ),

                    if (orders.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Divider(color: AppColors.surface),
                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 24,
                        runSpacing: 12,
                        children: [
                          OrderStatusCount(
                            label: 'Delivered',
                            count: countStatus('delivered'),
                            color: AppColors.success,
                          ),
                          OrderStatusCount(
                            label: 'Cancelled',
                            count: countStatus('cancelled'),
                            color: AppColors.error,
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
