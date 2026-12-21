import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/orders/viewmodels/admin_order_view_model.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_details_section.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_customer_details.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_delivery_address.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_items_list.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_status_actions.dart';
import 'package:wristern_app/features/admin/orders/widgets/order_status_badge.dart';
import 'package:wristern_app/features/shared/orders/models/order_model.dart';
import 'package:wristern_app/features/shared/orders/models/order_item_model.dart';

class AdminOrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;

  const AdminOrderDetailsScreen({super.key, required this.orderId});

  @override
  ConsumerState<AdminOrderDetailsScreen> createState() =>
      _AdminOrderDetailsScreenState();
}

class _AdminOrderDetailsScreenState
    extends ConsumerState<AdminOrderDetailsScreen> {
  late Future<OrderModel> _orderFuture;
  late Future<List<OrderItemModel>> _itemsFuture;

  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  void _loadOrder() {
    final viewModel = ref.read(adminOrderViewModelProvider.notifier);

    _orderFuture = viewModel.getOrderById(widget.orderId);
    _itemsFuture = viewModel.getOrderItems(widget.orderId);
  }

  Future<void> _updateStatus(String newStatus) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Update Order Status',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Are you sure you want to change this order status to $newStatus?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: BorderSide(
                      color: AppColors.textSecondary.withValues(alpha: 0.3),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: newStatus == 'cancelled'
                        ? AppColors.error
                        : AppColors.primary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Confirm'),
                ),
              ),
            ],
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isUpdating = true);

    try {
      await ref
          .read(adminOrderViewModelProvider.notifier)
          .updateOrderStatus(orderId: widget.orderId, newStatus: newStatus);

      if (!mounted) return;

      setState(_loadOrder);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order status updated successfully.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update order: $error')));
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
      ),
      body: FutureBuilder<OrderModel>(
        future: _orderFuture,
        builder: (context, orderSnapshot) {
          if (orderSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (orderSnapshot.hasError || !orderSnapshot.hasData) {
            return const Center(
              child: Text(
                'Unable to load order details.',
                style: TextStyle(color: AppColors.error),
              ),
            );
          }

          final order = orderSnapshot.data!;

          return FutureBuilder<List<OrderItemModel>>(
            future: _itemsFuture,
            builder: (context, itemsSnapshot) {
              if (itemsSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (itemsSnapshot.hasError || !itemsSnapshot.hasData) {
                return const Center(
                  child: Text(
                    'Unable to load order items.',
                    style: TextStyle(color: AppColors.error),
                  ),
                );
              }

              final items = itemsSnapshot.data!;

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  OrderDetailsSection(
                    title: 'Order Information',
                    trailing: OrderStatusBadge(status: order.status),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order ID: ${order.id}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Date: ${order.createdAt.toLocal().toString().split('.')[0]}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Payment Method: ${order.paymentMethod}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Payment Status: ${order.paymentStatus}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  OrderDetailsSection(
                    title: 'Customer Details',
                    child: OrderCustomerDetails(order: order),
                  ),
                  const SizedBox(height: 16),

                  OrderDetailsSection(
                    title: 'Delivery Address',
                    child: OrderDeliveryAddress(order: order),
                  ),
                  const SizedBox(height: 16),

                  OrderDetailsSection(
                    title: 'Ordered Products',
                    child: OrderItemsList(items: items),
                  ),
                  const SizedBox(height: 16),

                  OrderDetailsSection(
                    title: 'Order Summary',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Amount',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '₹${order.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  OrderDetailsSection(
                    title: 'Update Order Status',
                    child: OrderStatusActions(
                      status: order.status,
                      isLoading: _isUpdating,
                      onStatusUpdate: _updateStatus,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
