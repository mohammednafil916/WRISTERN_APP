import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wristern_app/features/shared/banners/models/banner_model.dart';
import 'package:wristern_app/features/shared/banners/repositories/banner_repository.dart';

final bannerRepositoryProvider = Provider<BannerRepository>((ref) {
  return BannerRepository(Supabase.instance.client);
});

final adminBannerViewModelProvider =
    AsyncNotifierProvider<AdminBannerViewModel, List<BannerModel>>(
      AdminBannerViewModel.new,
    );

class AdminBannerViewModel extends AsyncNotifier<List<BannerModel>> {
  late final BannerRepository _repository;

  @override
  Future<List<BannerModel>> build() async {
    _repository = ref.watch(bannerRepositoryProvider);
    return _repository.getBanners();
  }

  Future<void> refreshBanners() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _repository.getBanners());
  }
}
