import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/shared/profile/models/profile_model.dart';
import 'package:image_picker/image_picker.dart';

class ProfileRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<ProfileModel?> getMyProfile() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      return null;
    }

    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return ProfileModel.fromMap(response);
  }

  Future<void> updateProfile({required String fullName, String? phone}) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    await _supabase
        .from('profiles')
        .update({'full_name': fullName, 'phone': phone})
        .eq('id', user.id);
  }

  Future<String> uploadAvatar(XFile image) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    // Create a storage path using the user's ID.
    final filePath = '${user.id}/avatar';

    // Read the selected image.
    final imageBytes = await image.readAsBytes();

    // Upload the image to Supabase Storage.
    await _supabase.storage
        .from('profile-avatars')
        .uploadBinary(
          filePath,
          imageBytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: image.mimeType ?? 'image/jpeg',
          ),
        );

    // Get the public URL.
    final publicUrl = _supabase.storage
        .from('profile-avatars')
        .getPublicUrl(filePath);

    final imageUrl = '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';

    // Save the image URL in the user's profile.
    await _supabase
        .from('profiles')
        .update({'avatar_url': imageUrl})
        .eq('id', user.id);

    return imageUrl;
  }
}
