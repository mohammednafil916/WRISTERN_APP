class OrderItemModel {
  final String id;
  final String orderId;
  final String productId;
  // Product details saved when the order was placed.
  final String productName;
  final String? brandName;
  final String? referenceNo;
  final String? imageUrl;
  final int quantity;
  final double unitPrice;
  final DateTime createdAt;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    this.brandName,
    this.referenceNo,
    this.imageUrl,
    required this.quantity,
    required this.unitPrice,
    required this.createdAt,
  });

  // Convert Supabase data into an OrderItemModel.
  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'].toString(),
      orderId: map['order_id'].toString(),
      productId: map['product_id'].toString(),
      productName: map['product_name'] as String,
      brandName: map['brand_name'] as String?,
      referenceNo: map['reference_no'] as String?,
      imageUrl: map['image_url'] as String?,
      quantity: (map['quantity'] as num).toInt(),
      unitPrice: (map['unit_price'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
