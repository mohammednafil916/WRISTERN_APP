import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';
import 'package:wristern_app/features/user/favorites/repositories/favorite_repository.dart';

final favoriteViewModelProvider =
    AsyncNotifierProvider<FavoriteViewModel, List<ProductModel>>(
      FavoriteViewModel.new,
    );

class FavoriteViewModel extends AsyncNotifier<List<ProductModel>> {
  late FavoriteRepository _favoriteRepository;

  @override
  Future<List<ProductModel>> build() async {
    _favoriteRepository = FavoriteRepository();

    return _favoriteRepository.getFavoriteProducts();
  }

  // Add or remove a product from favorites.
  Future<void> toggleFavorite(ProductModel product) async {
    final currentFavorites = state.value ?? [];

    final isFavorite = currentFavorites.any(
      (favorite) => favorite.id == product.id,
    );

    try {
      if (isFavorite) {
        await _favoriteRepository.removeFavorite(product.id);
      } else {
        await _favoriteRepository.addFavorite(product.id);
      }

      // Refresh the favorites list after the operation.
      state = await AsyncValue.guard(
        () => _favoriteRepository.getFavoriteProducts(),
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  // Refresh favorites manually.
  Future<void> refreshFavorites() async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(
      () => _favoriteRepository.getFavoriteProducts(),
    );
  }
}
