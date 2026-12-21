import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:wristern_app/features/shared/banners/models/banner_model.dart';

class BannerRepository {
  final SupabaseClient _supabase;

  BannerRepository(this._supabase);

  static const Duration requestTimeout = Duration(seconds: 15);
  static const int maxImageSize = 5 * 1024 * 1024;
  static const String _bucketName = 'banner-images';

  static const Map<String, String> _contentTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  // Get all banners for Admin management.
  Future<List<BannerModel>> getBanners() async {
    try {
      final response = await _supabase
          .from('banners')
          .select()
          .order('display_order', ascending: true)
          .order('created_at', ascending: false)
          .timeout(requestTimeout);

      return response.map((banner) => BannerModel.fromMap(banner)).toList();
    } catch (error) {
      throw Exception('Failed to load banners: $error');
    }
  }

  // Get only active banners for the User home screen.
  Future<List<BannerModel>> getActiveBanners() async {
    try {
      final response = await _supabase
          .from('banners')
          .select()
          .eq('is_active', true)
          .order('display_order', ascending: true)
          .timeout(requestTimeout);

      return response.map((banner) => BannerModel.fromMap(banner)).toList();
    } catch (error) {
      throw Exception('Failed to load active banners: $error');
    }
  }

  // Upload one banner image to Supabase Storage.
  Future<String> uploadBannerImage(XFile image) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    final extension = image.name.split('.').last.toLowerCase();

    if (!_contentTypes.containsKey(extension)) {
      throw Exception('Use JPG, PNG or WebP images.');
    }

    final imageBytes = await image.readAsBytes();

    if (imageBytes.length > maxImageSize) {
      throw Exception('Banner image exceeds the 5 MB limit.');
    }

    final filePath =
        'banners/${user.id}/${DateTime.now().microsecondsSinceEpoch}.$extension';

    try {
      await _supabase.storage
          .from(_bucketName)
          .uploadBinary(
            filePath,
            imageBytes,
            fileOptions: FileOptions(
              upsert: false,
              contentType: _contentTypes[extension],
            ),
          )
          .timeout(requestTimeout);

      return _supabase.storage.from(_bucketName).getPublicUrl(filePath);
    } catch (error) {
      // Clean up the file if the upload partially succeeded.
      try {
        await _supabase.storage.from(_bucketName).remove([filePath]);
      } catch (_) {
        // Preserve the original upload error.
      }

      rethrow;
    }
  }

  // Convert a public banner image URL into its Storage file path.
  String? _getStoragePath(String imageUrl) {
    try {
      final uri = Uri.parse(imageUrl);
      final segments = uri.pathSegments;
      final publicIndex = segments.indexOf('public');

      if (publicIndex == -1 ||
          publicIndex + 1 >= segments.length ||
          segments[publicIndex + 1] != _bucketName) {
        return null;
      }

      final path = segments.skip(publicIndex + 2).join('/');

      return path.isEmpty ? null : path;
    } catch (_) {
      return null;
    }
  }

  // Delete images that are no longer referenced by any banner.
  Future<void> _deleteUnusedImages(List<String> imageUrls) async {
    if (imageUrls.isEmpty) return;

    try {
      final response = await _supabase
          .from('banners')
          .select('image_url')
          .timeout(requestTimeout);

      final referencedUrls = response
          .map((banner) => banner['image_url'])
          .whereType<String>()
          .toSet();

      final unusedPaths = imageUrls
          .where((url) => !referencedUrls.contains(url))
          .map(_getStoragePath)
          .whereType<String>()
          .toSet()
          .toList();

      if (unusedPaths.isNotEmpty) {
        await _supabase.storage
            .from(_bucketName)
            .remove(unusedPaths)
            .timeout(requestTimeout);
      }
    } catch (_) {
      // Storage cleanup failure should not undo database changes.
    }
  }

  // Add a new banner.
  Future<void> addBanner({
    required String title,
    String? subtitle,
    required String imageUrl,
    String buttonText = 'Shop Now',
    String? targetRoute,
    required int displayOrder,
    bool isActive = true,
  }) async {
    try {
      await _supabase
          .from('banners')
          .insert({
            'title': title.trim(),
            'subtitle': subtitle?.trim().isEmpty == true
                ? null
                : subtitle?.trim(),
            'image_url': imageUrl,
            'button_text': buttonText.trim().isEmpty
                ? 'Shop Now'
                : buttonText.trim(),
            'target_route': targetRoute?.trim().isEmpty == true
                ? null
                : targetRoute?.trim(),
            'display_order': displayOrder,
            'is_active': isActive,
          })
          .timeout(requestTimeout);
    } catch (_) {
      await _deleteUnusedImages([imageUrl]);
      rethrow;
    }
  }

  // Update an existing banner.
  Future<void> updateBanner({
    required String bannerId,
    required String title,
    String? subtitle,
    required String imageUrl,
    String buttonText = 'Shop Now',
    String? targetRoute,
    required int displayOrder,
    required bool isActive,
  }) async {
    final oldBanner = await _supabase
        .from('banners')
        .select('image_url')
        .eq('id', bannerId)
        .maybeSingle()
        .timeout(requestTimeout);

    if (oldBanner == null) {
      throw Exception('Banner not found.');
    }

    final oldImageUrl = oldBanner['image_url'] as String;

    try {
      await _supabase
          .from('banners')
          .update({
            'title': title.trim(),
            'subtitle': subtitle?.trim().isEmpty == true
                ? null
                : subtitle?.trim(),
            'image_url': imageUrl,
            'button_text': buttonText.trim().isEmpty
                ? 'Shop Now'
                : buttonText.trim(),
            'target_route': targetRoute?.trim().isEmpty == true
                ? null
                : targetRoute?.trim(),
            'display_order': displayOrder,
            'is_active': isActive,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', bannerId)
          .timeout(requestTimeout);
    } catch (_) {
      if (imageUrl != oldImageUrl) {
        await _deleteUnusedImages([imageUrl]);
      }
      rethrow;
    }

    if (imageUrl != oldImageUrl) {
      await _deleteUnusedImages([oldImageUrl]);
    }
  }

  // Delete a banner.
  Future<void> deleteBanner(String bannerId) async {
    final banner = await _supabase
        .from('banners')
        .select('image_url')
        .eq('id', bannerId)
        .maybeSingle()
        .timeout(requestTimeout);

    if (banner == null) {
      throw Exception('Banner not found.');
    }

    final imageUrl = banner['image_url'] as String;

    await _supabase
        .from('banners')
        .delete()
        .eq('id', bannerId)
        .timeout(requestTimeout);

    await _deleteUnusedImages([imageUrl]);
  }
}
