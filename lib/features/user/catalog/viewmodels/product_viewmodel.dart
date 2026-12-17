
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/user/catalog/models/catalog_filter_model.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/user/catalog/repositories/product_repository.dart';

class ProductViewModel extends AsyncNotifier<List<ProductModel>> {
  late ProductRepository _productRepository;

  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  String? _loadMoreError;

  String _searchQuery = '';

  // Stores the currently selected catalog filters.
  CatalogFilterModel _filters = const CatalogFilterModel();

  // Prevents older requests from overwriting newer results.
  int _requestId = 0;

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
  String? get loadMoreError => _loadMoreError;
  CatalogFilterModel get filters => _filters;

  @override
  Future<List<ProductModel>> build() async {
    _productRepository = ProductRepository();

    _requestId++;

    _currentPage = 1;
    _hasMore = true;
    _isLoadingMore = false;
    _loadMoreError = null;
    _searchQuery = '';
    _filters = const CatalogFilterModel();

    final products = await _productRepository.getProducts(
      page: _currentPage,
      searchQuery: _searchQuery,
      filters: _filters,
    );

    _hasMore = products.length == ProductRepository.pageSize;

    return products;
  }

  // Fetch complete product details using its ID.
  Future<ProductModel> getProductById(String productId) {
    return _productRepository.getProductById(productId);
  }

  // Refresh products while preserving the current search,
  // filters, sorting and already-loaded pages.
  Future<void> refreshProducts() async {
    final requestId = ++_requestId;
    final loadedPages = _currentPage;

    try {
      final refreshedProducts = <ProductModel>[];

      for (int page = 1; page <= loadedPages; page++) {
        final products = await _productRepository.getProducts(
          page: page,
          searchQuery: _searchQuery,
          filters: _filters,
        );

        refreshedProducts.addAll(products);

        if (products.length < ProductRepository.pageSize) {
          break;
        }
      }

      // Ignore outdated refresh requests.
      if (requestId != _requestId) return;

      _currentPage =
          (refreshedProducts.length / ProductRepository.pageSize).ceil();

      _hasMore = refreshedProducts.length >=
          _currentPage * ProductRepository.pageSize;

      _loadMoreError = null;

      state = AsyncData(refreshedProducts);
    } catch (error, stackTrace) {
      if (requestId != _requestId) return;

      // Keep existing products visible if refresh fails.
      final existingProducts = state.asData?.value;

      if (existingProducts != null) {
        _loadMoreError = error.toString();
        state = AsyncData(existingProducts);
      } else {
        state = AsyncError(error, stackTrace);
      }
    }
  }

  // Search products by name, brand, category or reference.
  Future<void> searchProducts(String searchQuery) async {
    final newSearchQuery = searchQuery.trim();

    if (newSearchQuery == _searchQuery) return;

    _searchQuery = newSearchQuery;

    await _fetchFirstPage();
  }

  // Update the selected catalog filters.
  Future<void> updateFilters(CatalogFilterModel newFilters) async {
    _filters = newFilters;

    await _fetchFirstPage();
  }

  // Remove all selected filters.
  Future<void> clearFilters() async {
    _filters = const CatalogFilterModel();

    await _fetchFirstPage();
  }

  // Fetch products from the first page.
  Future<void> _fetchFirstPage() async {
    final requestId = ++_requestId;

    _currentPage = 1;
    _hasMore = true;
    _isLoadingMore = false;
    _loadMoreError = null;

    state = const AsyncLoading<List<ProductModel>>();

    try {
      final products = await _productRepository.getProducts(
        page: _currentPage,
        searchQuery: _searchQuery,
        filters: _filters,
      );

      // Ignore results from an older request.
      if (requestId != _requestId) return;

      _hasMore = products.length == ProductRepository.pageSize;

      state = AsyncData(products);
    } catch (error, stackTrace) {
      if (requestId != _requestId) return;

      state = AsyncError(error, stackTrace);
    }
  }

  // Load the next page.
  Future<void> loadMoreProducts() async {
    if (_isLoadingMore || !_hasMore) return;

    final currentProducts = state.asData?.value;

    if (currentProducts == null) return;

    _isLoadingMore = true;
    _loadMoreError = null;

    final requestId = _requestId;

    try {
      final nextPage = _currentPage + 1;

      final newProducts = await _productRepository.getProducts(
        page: nextPage,
        searchQuery: _searchQuery,
        filters: _filters,
      );

      // Ignore results if search or filters changed.
      if (requestId != _requestId) return;

      _currentPage = nextPage;

      if (newProducts.length < ProductRepository.pageSize) {
        _hasMore = false;
      }

      state = AsyncData([...currentProducts, ...newProducts]);
    } catch (error) {
      if (requestId != _requestId) return;

      _loadMoreError = error.toString();
      state = AsyncData(currentProducts);
    } finally {
      if (requestId == _requestId) {
        _isLoadingMore = false;
      }
    }
  }
}

final productViewModelProvider =
    AsyncNotifierProvider<ProductViewModel, List<ProductModel>>(
  ProductViewModel.new,
);
