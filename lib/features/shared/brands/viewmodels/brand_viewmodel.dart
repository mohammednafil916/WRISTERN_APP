import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/shared/brands/repositories/brand_repository.dart';

class BrandViewModel extends AsyncNotifier<List<Map<String, dynamic>>> {
  late BrandRepository _brandRepository;

  @override
  Future<List<Map<String, dynamic>>> build() async {
    _brandRepository = BrandRepository();
    return await _brandRepository.getBrands();
  }

  Future<void> addBrand(String name) async {
    await _brandRepository.addBrand(name);
    ref.invalidateSelf();
  }

  Future<void> updateBrand(String id, String newName) async {
    await _brandRepository.updateBrand(id, newName);
    ref.invalidateSelf();
  }

  Future<bool> deleteBrand(String id) async {
    final isDeleted = await _brandRepository.deleteBrand(id);

    if (isDeleted) {
      ref.invalidateSelf();
    }

    return isDeleted;
  }
}

final brandViewModelProvider =
    AsyncNotifierProvider<BrandViewModel, List<Map<String, dynamic>>>(
      BrandViewModel.new,
    );
