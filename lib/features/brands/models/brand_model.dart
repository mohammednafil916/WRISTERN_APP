class BrandModel {
  final String id;
  final String name;
  final DateTime? createdAt;

  const BrandModel({required this.id, required this.name, this.createdAt});

  factory BrandModel.fromMap(Map<String, dynamic> map) {
    return BrandModel(
      id: map['id'],
      name: map['name'],
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }
}
