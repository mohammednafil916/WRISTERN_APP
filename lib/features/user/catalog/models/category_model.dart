class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String? parentId;
  final int sortOrder;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.parentId,
    required this.sortOrder,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'],
      name: map['name'],
      slug: map['slug'],
      parentId: map['parent_id'],
      sortOrder: map['sort_order'] ?? 0,
    );
  }
}
