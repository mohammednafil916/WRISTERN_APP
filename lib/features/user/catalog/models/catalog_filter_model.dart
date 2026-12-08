enum ProductSortOption { newest, priceLowToHigh, priceHighToLow }

class CatalogFilterModel {
  final String? brandId;
  final String? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final ProductSortOption sortOption;

  const CatalogFilterModel({
    this.brandId,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.sortOption = ProductSortOption.newest,
  });

  CatalogFilterModel copyWith({
    String? brandId,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    ProductSortOption? sortOption,
    bool clearBrand = false,
    bool clearCategory = false,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
  }) {
    return CatalogFilterModel(
      brandId: clearBrand ? null : (brandId ?? this.brandId),
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      sortOption: sortOption ?? this.sortOption,
    );
  }
}
