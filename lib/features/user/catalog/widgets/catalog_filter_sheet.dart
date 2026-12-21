import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/core/constants/app_colors.dart';
import 'package:wristern_app/features/shared/brands/viewmodels/brand_viewmodel.dart';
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
  Set<String> _selectedBrandIds = {};
  Set<String> _selectedCategoryIds = {};

  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;

  late ProductSortOption _selectedSortOption;

  @override
  void initState() {
    super.initState();

    _selectedBrandIds = widget.initialFilters.brandIds.toSet();
    _selectedCategoryIds = widget.initialFilters.categoryIds.toSet();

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

    if (_minPriceController.text.trim().isNotEmpty && minPrice == null) {
      _showError('Enter a valid minimum price.');
      return;
    }

    if (_maxPriceController.text.trim().isNotEmpty && maxPrice == null) {
      _showError('Enter a valid maximum price.');
      return;
    }

    if (minPrice != null && minPrice < 0) {
      _showError('Minimum price cannot be negative.');
      return;
    }

    if (maxPrice != null && maxPrice < 0) {
      _showError('Maximum price cannot be negative.');
      return;
    }

    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      _showError('Minimum price cannot be greater than maximum price.');
      return;
    }

    final filters = CatalogFilterModel(
      brandIds: _selectedBrandIds.toList(),
      categoryIds: _selectedCategoryIds.toList(),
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

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Widget _buildBrandSection() {
    final brandState = ref.watch(brandViewModelProvider);

    return brandState.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (error, stackTrace) => const Text(
        'Unable to load brands.',
        style: TextStyle(color: AppColors.error),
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

            final isSelected = _selectedBrandIds.contains(brandId);

            return FilterChip(
              label: Text(brandName),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedBrandIds.add(brandId);
                  } else {
                    _selectedBrandIds.remove(brandId);
                  }
                });
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              backgroundColor: AppColors.surface,
              side: BorderSide(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textSecondary.withValues(alpha: 0.3),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildCategorySection() {
    final categoryState = ref.watch(categoryViewModelProvider);

    return categoryState.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (error, stackTrace) => const Text(
        'Unable to load categories.',
        style: TextStyle(color: AppColors.error),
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
            final isSelected = _selectedCategoryIds.contains(category.id);

            return FilterChip(
              label: Text(category.name),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedCategoryIds.add(category.id);
                  } else {
                    _selectedCategoryIds.remove(category.id);
                  }
                });
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              backgroundColor: AppColors.surface,
              side: BorderSide(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textSecondary.withValues(alpha: 0.3),
              ),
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
            decoration: InputDecoration(
              labelText: 'Minimum Price',
              labelStyle: const TextStyle(color: AppColors.textSecondary),
              prefixText: '₹ ',
              prefixStyle: const TextStyle(color: AppColors.textPrimary),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _maxPriceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: 'Maximum Price',
              labelStyle: const TextStyle(color: AppColors.textSecondary),
              prefixText: '₹ ',
              prefixStyle: const TextStyle(color: AppColors.textPrimary),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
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
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      items: const [
        DropdownMenuItem(
          value: ProductSortOption.newest,
          child: Text('Newest First'),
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
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedSortOption = value;
          });
        }
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Center(
                child: Text(
                  'Filter Products',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _buildSectionTitle('Brand'),
              _buildBrandSection(),

              const SizedBox(height: 24),

              _buildSectionTitle('Category'),
              _buildCategorySection(),

              const SizedBox(height: 24),

              _buildSectionTitle('Price Range'),
              _buildPriceSection(),

              const SizedBox(height: 24),

              _buildSectionTitle('Sort By'),
              _buildSortSection(),

              const SizedBox(height: 28),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearFilters,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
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
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Apply Filters'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

