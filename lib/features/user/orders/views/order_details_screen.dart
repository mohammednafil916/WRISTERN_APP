import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/orders/models/order_model.dart';
import 'package:wristern_app/features/user/orders/viewmodels/order_viewmodel.dart';
import 'package:wristern_app/features/user/orders/widgets/order_item_card.dart';
import 'package:wristern_app/features/user/orders/widgets/order_status_timeline.dart';

class OrderDetailsScreen extends ConsumerStatefulWidget {
  final OrderModel order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  late Future _orderItemsFuture;

  @override
  void initState() {
    super.initState();
    _loadOrderItems();
  }

  void _loadOrderItems() {
    _orderItemsFuture = ref
        .read(orderViewModelProvider.notifier)
        .getOrderItems(widget.order.id);
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: FutureBuilder(
        future: _orderItemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Unable to load order details.',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      setState(_loadOrderItems);
                    },
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          final items = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${order.id.substring(0, 8).toUpperCase()}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Placed on ${_formatDate(order.createdAt)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 25),

                OrderStatusTimeline(status: order.status),

                const SizedBox(height: 25),

                _sectionTitle('Purchased Items'),

                const SizedBox(height: 12),

                if (items.isEmpty)
                  const Text(
                    'No items found for this order.',
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                else
                  ...items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OrderItemCard(item: item),
                    ),
                  ),

                const SizedBox(height: 15),

                _sectionTitle('Delivery Address'),

                const SizedBox(height: 12),

                _infoCard(
                  children: [
                    _infoRow('Name', order.fullName),
                    _infoRow('Phone', order.phone),
                    _infoRow('Address', order.addressLine1),
                    if (order.addressLine2 != null &&
                        order.addressLine2!.isNotEmpty)
                      _infoRow('Area', order.addressLine2!),
                    if (order.landmark != null && order.landmark!.isNotEmpty)
                      _infoRow('Landmark', order.landmark!),
                    _infoRow(
                      'City',
                      '${order.city}, ${order.state} - ${order.postalCode}',
                    ),
                    _infoRow('Country', order.country),
                  ],
                ),

                const SizedBox(height: 25),

                _sectionTitle('Payment Information'),

                const SizedBox(height: 12),

                _infoCard(
                  children: [
                    _infoRow(
                      'Payment Method',
                      order.paymentMethod.toUpperCase(),
                    ),
                    _infoRow(
                      'Payment Status',
                      order.paymentStatus.toUpperCase(),
                    ),
                    _infoRow(
                      'Total Amount',
                      '₹${order.totalAmount.toStringAsFixed(2)}',
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.primary,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _infoCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
