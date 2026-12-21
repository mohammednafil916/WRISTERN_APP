import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/user/catalog/models/catalog_filter_model.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/user/catalog/viewmodels/product_viewmodel.dart';
import 'package:wristern_app/features/user/catalog/viewmodels/category_viewmodel.dart';
import 'package:wristern_app/features/shared/brands/viewmodels/brand_viewmodel.dart';
import 'package:wristern_app/features/user/catalog/widgets/product_card.dart';
import 'package:wristern_app/features/user/catalog/widgets/catalog_search_field.dart';
import 'package:wristern_app/features/user/catalog/widgets/catalog_filter_button.dart';
import 'package:wristern_app/features/user/catalog/widgets/catalog_filter_sheet.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  final CatalogFilterModel? initialFilters;

  const CatalogScreen({super.key, this.initialFilters});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  CatalogFilterModel? _lastAppliedFilters;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    // Apply filters received from the Home screen.
    _lastAppliedFilters = widget.initialFilters;

    if (widget.initialFilters != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ref
            .read(productViewModelProvider.notifier)
            .updateFilters(widget.initialFilters!);
      });
    }
  }

  @override
  void didUpdateWidget(covariant CatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newFilters = widget.initialFilters;

    if (newFilters != null &&
        !_areFiltersEqual(_lastAppliedFilters, newFilters)) {
      _lastAppliedFilters = newFilters;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ref.read(productViewModelProvider.notifier).updateFilters(newFilters);
      });
    }
  }

  // Check whether two filter objects contain the same values.
  bool _areFiltersEqual(CatalogFilterModel? first, CatalogFilterModel second) {
    if (first == null) return false;

    return first.brandIds.length == second.brandIds.length &&
        first.brandIds.toSet().containsAll(second.brandIds) &&
        first.categoryIds.length == second.categoryIds.length &&
        first.categoryIds.toSet().containsAll(second.categoryIds) &&
        first.minPrice == second.minPrice &&
        first.maxPrice == second.maxPrice &&
        first.sortOption == second.sortOption;
  }

  // Detect when the user reaches the bottom of the product grid.
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      ref.read(productViewModelProvider.notifier).loadMoreProducts();
    }
  }

  // Search products when the user types.
  void _onSearchChanged(String value) {
    ref.read(productViewModelProvider.notifier).searchProducts(value);
    setState(() {});
  }

  // Count the currently applied filters.
  int _getActiveFilterCount() {
    final filters = ref.read(productViewModelProvider.notifier).filters;

    int count = 0;

    if (filters.brandIds.isNotEmpty) count++;
    if (filters.categoryIds.isNotEmpty) count++;
    if (filters.minPrice != null) count++;
    if (filters.maxPrice != null) count++;

    return count;
  }

  // Open the filter bottom sheet.
  void _openFilterSheet() {
    ref.invalidate(brandViewModelProvider);
    ref.invalidate(categoryViewModelProvider);

    final productViewModel = ref.read(productViewModelProvider.notifier);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      builder: (context) {
        return CatalogFilterSheet(
          initialFilters: productViewModel.filters,
          onApply: (filters) {
            productViewModel.updateFilters(filters);
          },
          onClear: () {
            productViewModel.clearFilters();
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text(
          'WRISTERN',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              context.push('/favorites');
            },
            icon: const Icon(Icons.favorite_border, color: AppColors.primary),
            tooltip: 'My Favorites',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search field.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: CatalogSearchField(
              controller: _searchController,
              onChanged: _onSearchChanged,
            ),
          ),

          // Filter button.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CatalogFilterButton(
                  onTap: _openFilterSheet,
                  activeFilterCount: _getActiveFilterCount(),
                ),
              ],
            ),
          ),

          // Product results section.
          Expanded(
            child: productState.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (error, stackTrace) => _buildErrorState(error),
              data: (products) => _buildProductList(products),
            ),
          ),
        ],
      ),
    );
  }

  // Display the product grid.
  Widget _buildProductList(List<ProductModel> products) {
    final viewModel = ref.read(productViewModelProvider.notifier);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Explore Watches',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${products.length} products',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),

        // Display a message when no products match.
        if (products.isEmpty)
          Expanded(
            child: Center(
              child: Text(
                _searchController.text.isEmpty
                    ? 'No products available.'
                    : 'No products found.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ),
          )
        else
          Expanded(
            child: GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 16,
                childAspectRatio: 0.62,
              ),
              itemCount: products.length + (viewModel.isLoadingMore ? 2 : 0),
              itemBuilder: (context, index) {
                if (index >= products.length) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                return ProductCard(product: products[index]);
              },
            ),
          ),

        // Pagination error and retry option.
        if (viewModel.loadMoreError != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextButton(
              onPressed: () {
                viewModel.loadMoreProducts();
              },
              child: const Text(
                'Could not load more products. Tap to retry.',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ),
      ],
    );
  }

  // Display the initial product loading error.
  Widget _buildErrorState(Object error) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Unable to load products.',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Text(
              error.toString(),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.invalidate(productViewModelProvider);
                },
                child: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

