import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wristern_app/features/shared/products/models/product_model.dart';

class AdminProductRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const Duration requestTimeout = Duration(seconds: 15);

  // Fetch all products for Admin management.
  Future<List<ProductModel>> getAllProducts() async {
    final response = await _supabase
        .from('products')
        .select('*, brands(name), categories(name)')
        .order('created_at', ascending: false)
        .timeout(requestTimeout);

    return response.map((product) => ProductModel.fromMap(product)).toList();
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
          'reference_no': referenceNo.trim(),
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
          'reference_no': referenceNo.trim(),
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
