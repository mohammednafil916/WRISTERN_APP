import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/brands/viewmodels/brand_viewmodel.dart';

class HomeBrandsSection extends ConsumerWidget {
  final void Function(String brandId, String brandName) onBrandTap;

  const HomeBrandsSection({super.key, required this.onBrandTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brandState = ref.watch(brandViewModelProvider);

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
                  'Shop by Brand',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Brand navigation will be connected later.
                  },
                  child: const Text(
                    'See All',
                    style: TextStyle(color: AppColors.primary, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          brandState.when(
            loading: () => const SizedBox(
              height: 100,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),

            error: (error, stackTrace) => const SizedBox(
              height: 100,
              child: Center(
                child: Text(
                  'Unable to load brands.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),

            data: (brands) {
              if (brands.isEmpty) {
                return const SizedBox(
                  height: 100,
                  child: Center(
                    child: Text(
                      'No brands available.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                );
              }

              return SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: brands.length,
                  itemBuilder: (context, index) {
                    final brand = brands[index];

                    final brandId = brand['id'].toString();
                    final brandName = brand['name'].toString();

                    return GestureDetector(
                      onTap: () {
                        onBrandTap(brandId, brandName);
                      },
                      child: Container(
                        width: 115,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              brandName,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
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

