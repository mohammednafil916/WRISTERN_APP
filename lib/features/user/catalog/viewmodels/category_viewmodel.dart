import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/user/catalog/models/category_model.dart';
import 'package:wristern_app/features/user/catalog/repositories/category_repository.dart';

class CategoryViewModel extends AsyncNotifier<List<CategoryModel>> {
  late CategoryRepository _categoryRepository;

  @override
  Future<List<CategoryModel>> build() async {
    _categoryRepository = CategoryRepository();

    return await _categoryRepository.getCategories();
  }
}

final categoryViewModelProvider =
    AsyncNotifierProvider<CategoryViewModel, List<CategoryModel>>(
      CategoryViewModel.new,
    );
