import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/user/catalog/models/catalog_filter_model.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class ProductRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const int pageSize = 12;
  static const Duration requestTimeout = Duration(seconds: 15);

  Future<List<ProductModel>> getProducts({
    required int page,
    String searchQuery = '',
    CatalogFilterModel filters = const CatalogFilterModel(),
  }) async {
    final response = await _supabase
        .rpc(
          'search_products',
          params: {
            'search_query': searchQuery.trim(),
            'page_number': page,
            'page_size': pageSize,
            'filter_brand_ids': filters.brandIds,
            'filter_category_ids': filters.categoryIds,
            'min_price': filters.minPrice,
            'max_price': filters.maxPrice,
            'sort_option': _getSortOptionValue(filters.sortOption),
          },
        )
        .timeout(requestTimeout);

    return (response as List)
        .map((product) => ProductModel.fromMap(product as Map<String, dynamic>))
        .toList();
  }

  // Fetch one product using its ID.
  Future<ProductModel> getProductById(String productId) async {
    final response = await _supabase
        .from('products')
        .select('*, brands(name), categories(name)')
        .eq('id', productId)
        .single()
        .timeout(requestTimeout);

    return ProductModel.fromMap(response);
  }

  String _getSortOptionValue(ProductSortOption option) {
    switch (option) {
      case ProductSortOption.newest:
        return 'newest';

      case ProductSortOption.priceLowToHigh:
        return 'price_low_to_high';

      case ProductSortOption.priceHighToLow:
        return 'price_high_to_low';
    }
  }
}
