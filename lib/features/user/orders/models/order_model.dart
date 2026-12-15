class OrderModel {
  final String id;
  final String userId;
  final double totalAmount;
  final String status;
  // Delivery address details.
  final String fullName;
  final String phone;
  final String addressLine1;
  final String? addressLine2;
  final String? landmark;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  // Payment details.
  final String paymentMethod;
  final String paymentStatus;
  // Order dates.
  final DateTime createdAt;
  final DateTime? updatedAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.fullName,
    required this.phone,
    required this.addressLine1,
    this.addressLine2,
    this.landmark,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.createdAt,
    this.updatedAt,
  });

  // Convert Supabase data into an OrderModel.
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'].toString(),
      userId: map['user_id'].toString(),
      totalAmount: (map['total_amount'] as num).toDouble(),
      status: map['status'] as String,
      fullName: map['full_name'] as String,
      phone: map['phone'] as String,
      addressLine1: map['address_line1'] as String,
      addressLine2: map['address_line2'] as String?,
      landmark: map['landmark'] as String?,
      city: map['city'] as String,
      state: map['state'] as String,
      postalCode: map['postal_code'] as String,
      country: map['country'] as String,
      paymentMethod: map['payment_method'] as String,
      paymentStatus: map['payment_status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }
}
