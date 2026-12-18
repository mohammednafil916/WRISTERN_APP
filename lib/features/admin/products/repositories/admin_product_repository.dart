import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminProductRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const Duration requestTimeout = Duration(seconds: 15);
  static const int maxImageSize = 5 * 1024 * 1024;
  static const String _bucketName = 'product-images';

  // Fetch all products for Admin management.
  Future<List<ProductModel>> getAllProducts() async {
    final response = await _supabase
        .from('products')
        .select('*, brands(name), categories(name)')
        .order('created_at', ascending: false)
        .timeout(requestTimeout);

    return response.map((product) => ProductModel.fromMap(product)).toList();
  }

  // Upload multiple product images to Supabase Storage.
  Future<List<String>> uploadProductImages(List<XFile> images) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    final uploadedPaths = <String>[];
    final imageUrls = <String>[];

    const contentTypes = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'webp': 'image/webp',
    };

    try {
      for (var i = 0; i < images.length; i++) {
        final image = images[i];
        final extension = image.name.split('.').last.toLowerCase();

        if (!contentTypes.containsKey(extension)) {
          throw Exception(
            'Unsupported image format: ${image.name}. Use JPG, PNG or WebP.',
          );
        }

        final imageBytes = await image.readAsBytes();

        if (imageBytes.length > maxImageSize) {
          throw Exception('${image.name} exceeds the 5 MB image limit.');
        }

        final filePath =
            'products/${user.id}/${DateTime.now().microsecondsSinceEpoch}_$i.$extension';

        await _supabase.storage
            .from(_bucketName)
            .uploadBinary(
              filePath,
              imageBytes,
              fileOptions: FileOptions(
                upsert: false,
                contentType: contentTypes[extension],
              ),
            )
            .timeout(requestTimeout);

        uploadedPaths.add(filePath);

        imageUrls.add(
          _supabase.storage.from(_bucketName).getPublicUrl(filePath),
        );
      }

      return imageUrls;
    } catch (error) {
      if (uploadedPaths.isNotEmpty) {
        try {
          await _supabase.storage.from(_bucketName).remove(uploadedPaths);
        } catch (_) {
          // Preserve the original upload error.
        }
      }

      rethrow;
    }
  }

  // Convert a public product image URL into its Storage file path.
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

  // Remove images only when no product or order item references them.
  Future<void> _deleteUnusedImages(List<String> imageUrls) async {
    if (imageUrls.isEmpty) return;

    try {
      // Get every product's current image URLs.
      final products = await _supabase
          .from('products')
          .select('image_urls')
          .timeout(requestTimeout);

      final referencedUrls = <String>{};

      for (final product in products) {
        final urls = product['image_urls'];

        if (urls is List) {
          referencedUrls.addAll(urls.whereType<String>());
        }
      }

      // Protect historical order item images.
      final orderItems = await _supabase
          .from('order_items')
          .select('image_url')
          .timeout(requestTimeout);

      for (final item in orderItems) {
        final url = item['image_url'];

        if (url is String && url.isNotEmpty) {
          referencedUrls.add(url);
        }
      }

      // Only delete URLs that are no longer referenced.
      final unusedPaths = imageUrls
          .where((url) => !referencedUrls.contains(url))
          .map(_getStoragePath)
          .whereType<String>()
          .toSet()
          .toList();

      if (unusedPaths.isNotEmpty) {
        await _supabase.storage.from(_bucketName).remove(unusedPaths);
      }
    } catch (_) {
      // Database changes should not be reported as failed
      // just because Storage cleanup failed.
      // Any remaining unused files can be cleaned up later.
    }
  }

  // Add a new product.
  Future<void> addProduct({
    required String brandId,
    required String categoryId,
    required String name,
    required String referenceNo,
    String? description,
    String? movementType,
    double? caseDiameterMm,
    String? waterResistance,
    required double price,
    required int stockQty,
    List<String> imageUrls = const [],
  }) async {
    try {
      await _supabase
          .from('products')
          .insert({
            'brand_id': brandId,
            'category_id': categoryId,
            'name': name.trim(),
            'reference_no': referenceNo.trim().isEmpty
                ? null
                : referenceNo.trim(),
            'description': description,
            'movement_type': movementType,
            'case_diameter_mm': caseDiameterMm,
            'water_resistance': waterResistance,
            'price': price,
            'stock_qty': stockQty,
            'image_urls': imageUrls,
          })
          .timeout(requestTimeout);
    } catch (_) {
      await _deleteUnusedImages(imageUrls);
      rethrow;
    }
  }

  // Update an existing product.
  Future<void> updateProduct({
    required String productId,
    required String brandId,
    required String categoryId,
    required String name,
    required String referenceNo,
    String? description,
    String? movementType,
    double? caseDiameterMm,
    String? waterResistance,
    required double price,
    required int stockQty,
    required List<String> imageUrls,
  }) async {
    final oldProduct = await _supabase
        .from('products')
        .select('image_urls')
        .eq('id', productId)
        .maybeSingle()
        .timeout(requestTimeout);

    if (oldProduct == null) {
      throw Exception('Product not found.');
    }

    final oldImageUrls = List<String>.from(oldProduct['image_urls'] ?? []);

    try {
      await _supabase
          .from('products')
          .update({
            'brand_id': brandId,
            'category_id': categoryId,
            'name': name.trim(),
            'reference_no': referenceNo.trim().isEmpty
                ? null
                : referenceNo.trim(),
            'description': description,
            'movement_type': movementType,
            'case_diameter_mm': caseDiameterMm,
            'water_resistance': waterResistance,
            'price': price,
            'stock_qty': stockQty,
            'image_urls': imageUrls,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', productId)
          .timeout(requestTimeout);
    } catch (_) {
      // Clean up newly uploaded images if the update fails.
      final newlyUploadedUrls = imageUrls
          .where((url) => !oldImageUrls.contains(url))
          .toList();

      await _deleteUnusedImages(newlyUploadedUrls);
      rethrow;
    }

    // Clean up old images removed during editing.
    final removedImageUrls = oldImageUrls
        .where((url) => !imageUrls.contains(url))
        .toList();

    await _deleteUnusedImages(removedImageUrls);
  }

  // Delete a product.
  Future<void> deleteProduct(String productId) async {
    final product = await _supabase
        .from('products')
        .select('image_urls')
        .eq('id', productId)
        .maybeSingle()
        .timeout(requestTimeout);

    if (product == null) {
      throw Exception('Product not found.');
    }

    final imageUrls = List<String>.from(product['image_urls'] ?? []);

    await _supabase
        .from('products')
        .delete()
        .eq('id', productId)
        .timeout(requestTimeout);

    // Preserve images referenced by other products or order items.
    await _deleteUnusedImages(imageUrls);
  }
}
