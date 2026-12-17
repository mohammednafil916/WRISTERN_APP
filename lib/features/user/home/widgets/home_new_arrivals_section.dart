import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/catalog/models/catalog_filter_model.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/user/catalog/repositories/product_repository.dart';
import 'package:wristern_app/features/user/catalog/widgets/product_card.dart';

// Fetch the latest products independently for the Home screen.
final homeNewArrivalsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final repository = ProductRepository();

  return repository.getProducts(
    page: 1,
    filters: const CatalogFilterModel(sortOption: ProductSortOption.newest),
  );
});

class HomeNewArrivalsSection extends ConsumerWidget {
  final VoidCallback onSeeAll;

  const HomeNewArrivalsSection({super.key, required this.onSeeAll});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsState = ref.watch(homeNewArrivalsProvider);

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'New Arrivals',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: onSeeAll,
                  child: const Text(
                    'See All',
                    style: TextStyle(color: AppColors.primary, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          productsState.when(
            loading: () => const SizedBox(
              height: 150,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
            error: (error, stackTrace) => const SizedBox(
              height: 120,
              child: Center(
                child: Text(
                  'Unable to load new arrivals.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
            data: (products) {
              if (products.isEmpty) {
                return const SizedBox(
                  height: 120,
                  child: Center(
                    child: Text(
                      'No new arrivals available.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                );
              }

              final displayedProducts = products.take(4).toList();

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayedProducts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.62,
                  ),
                  itemBuilder: (context, index) {
                    return ProductCard(product: displayedProducts[index]);
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
