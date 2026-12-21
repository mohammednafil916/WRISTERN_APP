import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wristern_app/features/shared/banners/repositories/banner_repository.dart';
import 'package:wristern_app/features/admin/banners/viewmodels/admin_banner_view_model.dart';

final adminBannerFormViewModelProvider =
    AsyncNotifierProvider<AdminBannerFormViewModel, void>(
      AdminBannerFormViewModel.new,
    );

class AdminBannerFormViewModel extends AsyncNotifier<void> {
  late BannerRepository _repository;

  @override
  Future<void> build() async {
    _repository = ref.watch(bannerRepositoryProvider);
  }

  Future<void> saveBanner({
    String? bannerId,
    required String title,
    String? subtitle,
    XFile? selectedImage,
    String? existingImageUrl,
    required String buttonText,
    String? targetRoute,
    required int displayOrder,
    required bool isActive,
  }) async {
    state = const AsyncLoading();

    try {
      String? imageUrl = existingImageUrl;

      // Upload a new image when one is selected.
      if (selectedImage != null) {
        imageUrl = await _repository.uploadBannerImage(selectedImage);
      }

      if (imageUrl == null || imageUrl.isEmpty) {
        throw Exception('Please select a banner image.');
      }

      if (bannerId == null) {
        await _repository.addBanner(
          title: title,
          subtitle: subtitle,
          imageUrl: imageUrl,
          buttonText: buttonText,
          targetRoute: targetRoute,
          displayOrder: displayOrder,
          isActive: isActive,
        );
      } else {
        await _repository.updateBanner(
          bannerId: bannerId,
          title: title,
          subtitle: subtitle,
          imageUrl: imageUrl,
          buttonText: buttonText,
          targetRoute: targetRoute,
          displayOrder: displayOrder,
          isActive: isActive,
        );
      }

      // Refresh the admin banner list after saving.
      await ref.read(adminBannerViewModelProvider.notifier).refreshBanners();

      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}
