enum ProductSortOption { newest, priceLowToHigh, priceHighToLow }

class CatalogFilterModel {
  final List<String> brandIds;
  final List<String> categoryIds;
  final double? minPrice;
  final double? maxPrice;
  final ProductSortOption sortOption;

  const CatalogFilterModel({
    this.brandIds = const [],
    this.categoryIds = const [],
    this.minPrice,
    this.maxPrice,
    this.sortOption = ProductSortOption.newest,
  });

  CatalogFilterModel copyWith({
    List<String>? brandIds,
    List<String>? categoryIds,
    double? minPrice,
    double? maxPrice,
    ProductSortOption? sortOption,
    bool clearBrands = false,
    bool clearCategories = false,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
  }) {
    return CatalogFilterModel(
      brandIds: clearBrands ? [] : (brandIds ?? this.brandIds),
      categoryIds: clearCategories ? [] : (categoryIds ?? this.categoryIds),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      sortOption: sortOption ?? this.sortOption,
    );
  }
}
