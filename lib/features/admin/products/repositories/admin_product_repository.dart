import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminProductRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const Duration requestTimeout = Duration(seconds: 15);
  static const int maxImageSize = 5 * 1024 * 1024;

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
            'Unsupported image format: ${image.name}. '
            'Use JPG, PNG or WebP.',
          );
        }

        final imageBytes = await image.readAsBytes();

        if (imageBytes.length > maxImageSize) {
          throw Exception('${image.name} exceeds the 5 MB image limit.');
        }

        final filePath =
            'products/${user.id}/${DateTime.now().microsecondsSinceEpoch}_$i.$extension';

        await _supabase.storage
            .from('product-images')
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

        final publicUrl = _supabase.storage
            .from('product-images')
            .getPublicUrl(filePath);

        imageUrls.add(publicUrl);
      }

      return imageUrls;
    } catch (error) {
      // Remove already uploaded images if a later upload fails.
      if (uploadedPaths.isNotEmpty) {
        await _supabase.storage.from('product-images').remove(uploadedPaths);
      }

      rethrow;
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
  }

  // Delete a product.
  Future<void> deleteProduct(String productId) async {
    await _supabase
        .from('products')
        .delete()
        .eq('id', productId)
        .timeout(requestTimeout);
  }
}
