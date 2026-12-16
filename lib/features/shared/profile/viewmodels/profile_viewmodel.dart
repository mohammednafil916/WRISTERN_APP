import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wristern_app/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:wristern_app/features/shared/profile/models/profile_model.dart';
import 'package:wristern_app/features/shared/profile/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

class ProfileViewModel extends AsyncNotifier<ProfileModel?> {
  late ProfileRepository _repository;

  @override
  Future<ProfileModel?> build() async {
    _repository = ref.watch(profileRepositoryProvider);

    // Wait for authentication to finish loading.
    final authState = await ref.watch(authViewModelProvider.future);

    // No profile is needed when nobody is logged in.
    if (authState.session == null) {
      return null;
    }

    // Load the current user's profile.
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
