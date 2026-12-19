class AdminCategoryModel {
  final String id;
  final String name;
  final String slug;
  final String? parentId;
  final int sortOrder;

  const AdminCategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.parentId,
    required this.sortOrder,
  });

  factory AdminCategoryModel.fromMap(Map<String, dynamic> map) {
    return AdminCategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      slug: map['slug'] as String,
      parentId: map['parent_id'] as String?,
      sortOrder: map['sort_order'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'slug': slug,
      'parent_id': parentId,
      'sort_order': sortOrder,
    };
  }

  AdminCategoryModel copyWith({
    String? name,
    String? slug,
    String? parentId,
    int? sortOrder,
  }) {
    return AdminCategoryModel(
      id: id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      parentId: parentId ?? this.parentId,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
