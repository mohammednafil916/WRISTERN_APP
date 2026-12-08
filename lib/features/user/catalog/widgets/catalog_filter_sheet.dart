import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/brands/viewmodels/brand_viewmodel.dart';
import 'package:wristern_app/features/user/catalog/models/catalog_filter_model.dart';
import 'package:wristern_app/features/user/catalog/models/category_model.dart';
import 'package:wristern_app/features/user/catalog/viewmodels/category_viewmodel.dart';

class CatalogFilterSheet extends ConsumerStatefulWidget {
  final CatalogFilterModel initialFilters;
  final ValueChanged<CatalogFilterModel> onApply;
  final VoidCallback onClear;

  const CatalogFilterSheet({
    super.key,
    required this.initialFilters,
    required this.onApply,
    required this.onClear,
  });

  @override
  ConsumerState<CatalogFilterSheet> createState() => _CatalogFilterSheetState();
}

class _CatalogFilterSheetState extends ConsumerState<CatalogFilterSheet> {
  String? _selectedBrandId;
  String? _selectedCategoryId;

  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;

  late ProductSortOption _selectedSortOption;

  @override
  void initState() {
    super.initState();

    _selectedBrandId = widget.initialFilters.brandId;
    _selectedCategoryId = widget.initialFilters.categoryId;

    _minPriceController = TextEditingController(
      text: widget.initialFilters.minPrice?.toString() ?? '',
    );

    _maxPriceController = TextEditingController(
      text: widget.initialFilters.maxPrice?.toString() ?? '',
    );

    _selectedSortOption = widget.initialFilters.sortOption;
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final minPrice = double.tryParse(_minPriceController.text.trim());
    final maxPrice = double.tryParse(_maxPriceController.text.trim());

    if (minPrice != null && minPrice < 0 || maxPrice != null && maxPrice < 0) {
      _showMessage('Price cannot be negative.');
      return;
    }

    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      _showMessage('Minimum price cannot exceed maximum price.');
      return;
    }

    final filters = CatalogFilterModel(
      brandId: _selectedBrandId,
      categoryId: _selectedCategoryId,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sortOption: _selectedSortOption,
    );

    widget.onApply(filters);
    Navigator.pop(context);
  }

  void _clearFilters() {
    widget.onClear();
    Navigator.pop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildBrandSection() {
    final brandsAsync = ref.watch(brandViewModelProvider);

    return brandsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Text(
        'Unable to load brands: $error',
        style: const TextStyle(color: AppColors.error),
      ),
      data: (brands) {
        if (brands.isEmpty) {
          return const Text(
            'No brands available.',
            style: TextStyle(color: AppColors.textSecondary),
          );
        }

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: brands.map((brand) {
            final brandId = brand['id'].toString();
            final brandName = brand['name'].toString();
            final isSelected = _selectedBrandId == brandId;

            return ChoiceChip(
              label: Text(brandName),
              selected: isSelected,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.background
                    : AppColors.textPrimary,
              ),
              onSelected: (selected) {
                setState(() {
                  _selectedBrandId = selected ? brandId : null;
                });
              },
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildCategorySection() {
    final categoriesAsync = ref.watch(categoryViewModelProvider);

    return categoriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Text(
        'Unable to load categories: $error',
        style: const TextStyle(color: AppColors.error),
      ),
      data: (categories) {
        if (categories.isEmpty) {
          return const Text(
            'No categories available.',
            style: TextStyle(color: AppColors.textSecondary),
          );
        }

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((CategoryModel category) {
            final isSelected = _selectedCategoryId == category.id;

            return ChoiceChip(
              label: Text(category.name),
              selected: isSelected,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.background
                    : AppColors.textPrimary,
              ),
              onSelected: (selected) {
                setState(() {
                  _selectedCategoryId = selected ? category.id : null;
                });
              },
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildPriceSection() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _minPriceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Minimum price',
              prefixText: '₹ ',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _maxPriceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Maximum price',
              prefixText: '₹ ',
              border: OutlineInputBorder(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSortSection() {
    return DropdownButtonFormField<ProductSortOption>(
      initialValue: _selectedSortOption,
      dropdownColor: AppColors.surface,
      decoration: const InputDecoration(border: OutlineInputBorder()),
      style: const TextStyle(color: AppColors.textPrimary),
      items: const [
        DropdownMenuItem(
          value: ProductSortOption.newest,
          child: Text('Newest'),
        ),
        DropdownMenuItem(
          value: ProductSortOption.priceLowToHigh,
          child: Text('Price: Low to High'),
        ),
        DropdownMenuItem(
          value: ProductSortOption.priceHighToLow,
          child: Text('Price: High to Low'),
        ),
      ],
      onChanged: (option) {
        if (option != null) {
          setState(() {
            _selectedSortOption = option;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Filter Products',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Brand',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildBrandSection(),
            const SizedBox(height: 24),
            const Text(
              'Category',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildCategorySection(),
            const SizedBox(height: 24),
            const Text(
              'Price Range',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildPriceSection(),
            const SizedBox(height: 24),
            const Text(
              'Sort By',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildSortSection(),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clearFilters,
                    child: const Text('Clear All'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                    ),
                    child: const Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
