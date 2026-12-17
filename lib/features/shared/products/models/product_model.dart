class ProductModel {
  final String id;
  final String sku;
  final String brandId;
  final String categoryId;
  final String name;
  final String referenceNo;
  final String? description;
  final String? movementType;
  final double? caseDiameterMm;
  final String? waterResistance;
  final double price;
  final int stockQty;
  final List<String> imageUrls;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? brandName;
  final String? categoryName;

  const ProductModel({
    required this.id,
    required this.sku,
    required this.brandId,
    required this.categoryId,
    required this.name,
    required this.referenceNo,
    this.description,
    this.movementType,
    this.caseDiameterMm,
    this.waterResistance,
    required this.price,
    required this.stockQty,
    required this.imageUrls,
    required this.createdAt,
    required this.updatedAt,
    this.brandName,
    this.categoryName,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    final brand = map['brands'];
    final category = map['categories'];

    return ProductModel(
      id: map['id'],
      sku: map['sku'],
      brandId: map['brand_id'],
      categoryId: map['category_id'],
      name: map['name'],
      referenceNo: map['reference_no'] ?? '',
      description: map['description'],
      movementType: map['movement_type'],
      caseDiameterMm: (map['case_diameter_mm'] as num?)?.toDouble(),
      waterResistance: map['water_resistance'],
      price: (map['price'] as num).toDouble(),
      stockQty: map['stock_qty'],
      imageUrls: (map['image_urls'] as List<dynamic>? ?? [])
          .map((url) => url.toString())
          .toList(),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      brandName:
          map['brand_name'] ?? (brand is Map ? brand['name'] as String? : null),
      categoryName:
          map['category_name'] ??
          (category is Map ? category['name'] as String? : null),
    );
  }
}
