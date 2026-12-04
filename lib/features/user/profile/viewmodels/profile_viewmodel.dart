import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/user/profile/models/profile_model.dart';
import 'package:wristern_app/features/user/profile/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

class ProfileViewModel extends AsyncNotifier<ProfileModel?> {
  late ProfileRepository _repository;

  @override
  Future<ProfileModel?> build() async {
    _repository = ref.watch(profileRepositoryProvider);

    return _repository.getMyProfile();
  }

  Future<void> updateProfile({required String fullName, String? phone}) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await _repository.updateProfile(fullName: fullName, phone: phone);

      return _repository.getMyProfile();
    });
  }
}

final profileViewModelProvider =
    AsyncNotifierProvider<ProfileViewModel, ProfileModel?>(
      ProfileViewModel.new,
    );
