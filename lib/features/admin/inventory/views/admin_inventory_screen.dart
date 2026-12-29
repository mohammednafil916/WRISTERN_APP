import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/admin/inventory/viewmodels/admin_inventory_view_model.dart';
import 'package:wristern_app/features/admin/inventory/widgets/inventory_summary_card.dart';
import 'package:wristern_app/features/admin/inventory/widgets/inventory_filter_bar.dart';
import 'package:wristern_app/features/admin/inventory/widgets/inventory_product_card.dart';
import 'package:wristern_app/features/admin/inventory/widgets/inventory_empty_state.dart';

class AdminInventoryScreen extends ConsumerStatefulWidget {
  const AdminInventoryScreen({super.key});

  @override
  ConsumerState<AdminInventoryScreen> createState() =>
      _AdminInventoryScreenState();
}

class _AdminInventoryScreenState extends ConsumerState<AdminInventoryScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'All';

  Future<void> _adjustStock({
    required String productId,
    required int quantityChange,
  }) async {
    try {
      final updatedStock = await ref
          .read(adminInventoryViewModelProvider.notifier)
          .adjustStock(productId: productId, quantityChange: quantityChange);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Stock updated successfully. New stock: $updatedStock',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to update stock: $e',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final inventoryState = ref.watch(adminInventoryViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () {
          return ref
              .read(adminInventoryViewModelProvider.notifier)
              .refreshInventory();
        },
        child: inventoryState.when(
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
                  'Unable to load inventory.',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () {
                    ref.invalidate(adminInventoryViewModelProvider);
                  },
                  child: const Text(
                    'Try Again',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
          data: (products) {
            final totalProducts = products.length;

            final inStockCount = products
                .where((product) => product.stockQty > 5)
                .length;

            final lowStockCount = products
                .where(
                  (product) => product.stockQty > 0 && product.stockQty <= 5,
                )
                .length;

            final outOfStockCount = products
                .where((product) => product.stockQty == 0)
                .length;

            final filteredProducts = products.where((product) {
              final query = _searchQuery.toLowerCase();

              final matchesSearch =
                  product.name.toLowerCase().contains(query) ||
                  product.sku.toLowerCase().contains(query);

              final matchesFilter = switch (_selectedFilter) {
                'In Stock' => product.stockQty > 5,
                'Low Stock' => product.stockQty > 0 && product.stockQty <= 5,
                'Out of Stock' => product.stockQty == 0,
                _ => true,
              };

              return matchesSearch && matchesFilter;
            }).toList();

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
                      'Inventory Management',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Monitor and manage your product stock.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Inventory summary cards.
                    GridView.count(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisExtent: 116,
                      children: [
                        InventorySummaryCard(
                          title: 'Total Products',
                          count: totalProducts,
                          icon: Icons.inventory_2_outlined,
                          color: AppColors.primary,
                        ),
                        InventorySummaryCard(
                          title: 'In Stock',
                          count: inStockCount,
                          icon: Icons.check_circle_outline,
                          color: Colors.green,
                        ),
                        InventorySummaryCard(
                          title: 'Low Stock',
                          count: lowStockCount,
                          icon: Icons.warning_amber_outlined,
                          color: Colors.orange,
                        ),
                        InventorySummaryCard(
                          title: 'Out of Stock',
                          count: outOfStockCount,
                          icon: Icons.remove_shopping_cart_outlined,
                          color: Colors.red,
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Product Stock',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    InventoryFilterBar(
                      selectedFilter: _selectedFilter,
                      onSearchChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      onFilterChanged: (value) {
                        setState(() {
                          _selectedFilter = value;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    Text(
                      '${filteredProducts.length} products found',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (filteredProducts.isEmpty)
                      InventoryEmptyState(
                        title: products.isEmpty
                            ? 'No Products Available'
                            : 'No Matching Products',
                        message: products.isEmpty
                            ? 'Add products before managing inventory.'
                            : 'Try changing your search or stock filter.',
                      )
                    else
                      ...filteredProducts.map(
                        (product) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InventoryProductCard(
                            product: product,
                            onIncrease: () {
                              _adjustStock(
                                productId: product.id,
                                quantityChange: 1,
                              );
                            },
                            onDecrease: () {
                              _adjustStock(
                                productId: product.id,
                                quantityChange: -1,
                              );
                            },
                          ),
                        ),
                      ),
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
