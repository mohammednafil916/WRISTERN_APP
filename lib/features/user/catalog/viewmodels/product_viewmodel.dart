import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/user/catalog/models/product_model.dart';
import 'package:wristern_app/features/user/catalog/repositories/product_repository.dart';

class ProductViewModel extends AsyncNotifier<List<ProductModel>> {
  late ProductRepository _productRepository;

  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  String? _loadMoreError;

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
  String? get loadMoreError => _loadMoreError;

  @override
  Future<List<ProductModel>> build() async {
    _productRepository = ProductRepository();

    _currentPage = 1;
    _hasMore = true;
    _isLoadingMore = false;
    _loadMoreError = null;

    final products = await _productRepository.getProducts(page: _currentPage);

    _hasMore = products.length == ProductRepository.pageSize;

    return products;
  }

  Future<void> loadMoreProducts() async {
    // Prevent duplicate requests.
    if (_isLoadingMore || !_hasMore) return;

    // Get the currently loaded products.
    final currentProducts = state.asData?.value;

    if (currentProducts == null) return;

    _isLoadingMore = true;
    _loadMoreError = null;

    try {
      final nextPage = _currentPage + 1;

      // Fetch the next page from Supabase.
      final newProducts = await _productRepository.getProducts(page: nextPage);

      _currentPage = nextPage;

      // Check whether more products are available.
      if (newProducts.length < ProductRepository.pageSize) {
        _hasMore = false;
      }

      // Combine existing products with newly fetched products.
      state = AsyncData([...currentProducts, ...newProducts]);
    } catch (error) {
      _loadMoreError = error.toString();

      // Preserve existing products if the request fails.
      state = AsyncData(currentProducts);
    } finally {
      _isLoadingMore = false;
    }
  }
}

final productViewModelProvider =
    AsyncNotifierProvider<ProductViewModel, List<ProductModel>>(
      ProductViewModel.new,
    );
