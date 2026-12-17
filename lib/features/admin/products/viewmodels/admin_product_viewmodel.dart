import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wristern_app/features/admin/products/repositories/admin_product_repository.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

final adminProductRepositoryProvider = Provider<AdminProductRepository>((ref) {
  return AdminProductRepository();
});

class AdminProductViewModel extends AsyncNotifier<List<ProductModel>> {
  late AdminProductRepository _repository;

  @override
  Future<List<ProductModel>> build() async {
    _repository = ref.read(adminProductRepositoryProvider);

    return _repository.getAllProducts();
  }

  // Refresh the product list.
  Future<void> refreshProducts() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _repository.getAllProducts());
  }

  // Upload selected product images to Supabase Storage.
  Future<List<String>> uploadProductImages(List<XFile> images) {
    return _repository.uploadProductImages(images);
  }

  // Add a product and refresh the list.
  Future<void> addProduct({
    required String brandId,
    required String categoryId,
    required String name,
    required String referenceNo,
    String? description,
    String? movementType,
    double? caseDiameterMm,
    String? waterResistance,
    required double price,
    required int stockQty,
    List<String> imageUrls = const [],
  }) async {
    await _repository.addProduct(
      brandId: brandId,
      categoryId: categoryId,
      name: name,
      referenceNo: referenceNo,
      description: description,
      movementType: movementType,
      caseDiameterMm: caseDiameterMm,
      waterResistance: waterResistance,
      price: price,
      stockQty: stockQty,
      imageUrls: imageUrls,
    );

    await refreshProducts();
  }

  // Update a product and refresh the list.
  Future<void> updateProduct({
    required String productId,
    required String brandId,
    required String categoryId,
    required String name,
    required String referenceNo,
    String? description,
    String? movementType,
    double? caseDiameterMm,
    String? waterResistance,
    required double price,
    required int stockQty,
    required List<String> imageUrls,
  }) async {
    await _repository.updateProduct(
      productId: productId,
      brandId: brandId,
      categoryId: categoryId,
      name: name,
      referenceNo: referenceNo,
      description: description,
      movementType: movementType,
      caseDiameterMm: caseDiameterMm,
      waterResistance: waterResistance,
      price: price,
      stockQty: stockQty,
      imageUrls: imageUrls,
    );

    await refreshProducts();
  }

  // Delete a product and refresh the list.
  Future<void> deleteProduct(String productId) async {
    await _repository.deleteProduct(productId);

    await refreshProducts();
  }
}

final adminProductViewModelProvider =
    AsyncNotifierProvider<AdminProductViewModel, List<ProductModel>>(
      AdminProductViewModel.new,
    );
