class BannerModel {
  final String id;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final String buttonText;
  final String? targetRoute;
  final int displayOrder;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const BannerModel({
    required this.id,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.buttonText = 'Shop Now',
    this.targetRoute,
    required this.displayOrder,
    required this.isActive,
    required this.createdAt,
    this.updatedAt,
  });

  factory BannerModel.fromMap(Map<String, dynamic> map) {
    return BannerModel(
      id: map['id'].toString(),
      title: map['title'] as String,
      subtitle: map['subtitle'] as String?,
      imageUrl: map['image_url'] as String,
      buttonText: map['button_text'] as String? ?? 'Shop Now',
      targetRoute: map['target_route'] as String?,
      displayOrder: map['display_order'] as int? ?? 0,
      isActive: map['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(map['created_at'].toString()),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
      'button_text': buttonText,
      'target_route': targetRoute,
      'display_order': displayOrder,
      'is_active': isActive,
    };
  }

  BannerModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? imageUrl,
    String? buttonText,
    String? targetRoute,
    int? displayOrder,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BannerModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      buttonText: buttonText ?? this.buttonText,
      targetRoute: targetRoute ?? this.targetRoute,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
