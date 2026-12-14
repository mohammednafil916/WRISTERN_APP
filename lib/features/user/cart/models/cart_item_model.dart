class CartItemModel {
  final String productId;
  final String name;
  final String? brandName;
  final double price;
  final int quantity;
  final String? imageUrl;
  final int stockQty;

  const CartItemModel({
    required this.productId,
    required this.name,
    this.brandName,
    required this.price,
    required this.quantity,
    this.imageUrl,
    required this.stockQty,
  });

  // Create a copy with updated values.
  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      productId: productId,
      name: name,
      brandName: brandName,
      price: price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl,
      stockQty: stockQty,
    );
  }

  // Convert cart item into a Map for local storage.
  Map<String, dynamic> toMap() {
    return {
      'product_id': productId,
      'name': name,
      'brand_name': brandName,
      'price': price,
      'quantity': quantity,
      'image_url': imageUrl,
      'stock_qty': stockQty,
    };
  }

  // Create a cart item from stored Map data.
  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      productId: map['product_id'] as String,
      name: map['name'] as String,
      brandName: map['brand_name'] as String?,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      imageUrl: map['image_url'] as String?,
      stockQty: map['stock_qty'] as int,
    );
  }
}
