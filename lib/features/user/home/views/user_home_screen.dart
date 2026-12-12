import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/core/constants/app_constants.dart';
import 'package:wristern_app/features/user/catalog/models/catalog_filter_model.dart';
import 'package:wristern_app/features/user/home/widgets/home_banner.dart';
import 'package:wristern_app/features/user/home/widgets/home_brands_section.dart';
import 'package:wristern_app/features/user/home/widgets/home_categories_section.dart';
import 'package:wristern_app/features/user/home/widgets/home_top_picks_section.dart';
import 'package:wristern_app/features/user/home/widgets/home_new_arrivals_section.dart';

class UserHomeScreen extends ConsumerWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        backgroundColor: AppColors.surface,
        actions: [
          IconButton(
            tooltip: 'Cart',
            icon: const Icon(
              Icons.shopping_bag_outlined,
              color: AppColors.primary,
            ),
            onPressed: () {
              // Cart navigation will be connected later.
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Hero banner.
            HomeBanner(
              onShopNow: () {
                context.go('/catalog');
              },
            ),

            // Shop by brand.
            HomeBrandsSection(
              onBrandTap: (brandId, brandName) {
                context.go(
                  '/catalog',
                  extra: CatalogFilterModel(brandIds: [brandId]),
                );
              },
            ),

            // Shop by category.
            HomeCategoriesSection(
              onCategoryTap: (categoryId, categoryName) {
                context.go(
                  '/catalog',
                  extra: CatalogFilterModel(categoryIds: [categoryId]),
                );
              },
            ),

            // Top picks.
            HomeTopPicksSection(
              onSeeAll: () {
                context.go('/catalog');
              },
            ),

            // New arrivals.
            HomeNewArrivalsSection(
              onSeeAll: () {
                context.go('/catalog');
              },
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
