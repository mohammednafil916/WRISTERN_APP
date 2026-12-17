import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/core/constants/app_colors.dart';

class DashboardLowStock extends StatelessWidget {
  const DashboardLowStock({super.key});

  Future<List<Map<String, dynamic>>> _getLowStockProducts() async {
    final response = await Supabase.instance.client
        .from('products')
        .select('name, reference_no, stock_qty')
        .lte('stock_qty', 5)
        .order('stock_qty');

    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Low Stock Products',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),

          FutureBuilder<List<Map<String, dynamic>>>(
            future: _getLowStockProducts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return const Text(
                  'Unable to load low-stock products.',
                  style: TextStyle(color: AppColors.textSecondary),
                );
              }

              final products = snapshot.data ?? [];

              if (products.isEmpty) {
                return const Text(
                  'All products have sufficient stock.',
                  style: TextStyle(color: AppColors.textSecondary),
                );
              }

              return Column(
                children: products.map((product) {
                  final stock = product['stock_qty'] as int;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name'] as String,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product['reference_no'] as String,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '$stock left',
                          style: TextStyle(
                            color: stock == 0 ? Colors.red : Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
