import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wristern_app/features/shared/profile/models/profile_model.dart';
import 'package:wristern_app/features/shared/profile/repositories/profile_repository.dart';
import 'package:image_picker/image_picker.dart';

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

  Future<void> uploadAvatar(XFile image) async {
    await _repository.uploadAvatar(image);

    final updatedProfile = await _repository.getMyProfile();

    state = AsyncData(updatedProfile);
  }
}

final profileViewModelProvider =
    AsyncNotifierProvider<ProfileViewModel, ProfileModel?>(
      ProfileViewModel.new,
    );
