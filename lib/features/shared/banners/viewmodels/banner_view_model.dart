import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/shared/banners/models/banner_model.dart';
import 'package:wristern_app/features/shared/banners/repositories/banner_repository.dart';

final sharedBannerRepositoryProvider = Provider<BannerRepository>((ref) {
  return BannerRepository(Supabase.instance.client);
});

final activeBannersProvider = FutureProvider<List<BannerModel>>((ref) {
  final repository = ref.watch(sharedBannerRepositoryProvider);

  return repository.getActiveBanners();
});
