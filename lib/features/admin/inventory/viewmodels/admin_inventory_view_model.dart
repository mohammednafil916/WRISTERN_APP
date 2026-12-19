import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/admin/inventory/repositories/admin_inventory_repository.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

final adminInventoryRepositoryProvider = Provider<AdminInventoryRepository>((
  ref,
) {
  return AdminInventoryRepository();
});

final adminInventoryViewModelProvider =
    AsyncNotifierProvider<AdminInventoryViewModel, List<ProductModel>>(
      AdminInventoryViewModel.new,
    );

class AdminInventoryViewModel extends AsyncNotifier<List<ProductModel>> {
  late AdminInventoryRepository _repository;

  @override
  Future<List<ProductModel>> build() async {
    _repository = ref.read(adminInventoryRepositoryProvider);
    return _repository.getInventoryProducts();
  }

  Future<void> refreshInventory() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _repository.getInventoryProducts());
  }

  Future<int> adjustStock({
    required String productId,
    required int quantityChange,
  }) async {
    final updatedStock = await _repository.adjustStock(
      productId: productId,
      quantityChange: quantityChange,
    );

    // Refresh inventory after successful adjustment.
    state = await AsyncValue.guard(() => _repository.getInventoryProducts());

    return updatedStock;
  }
}
