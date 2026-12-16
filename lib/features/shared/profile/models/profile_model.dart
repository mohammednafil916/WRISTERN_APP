class ProfileModel {
  final String id;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String role;
  final DateTime updatedAt;

  const ProfileModel({
    required this.id,
    this.fullName,
    this.email,
    this.phone,
    this.avatarUrl,
    required this.role,
    required this.updatedAt,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] as String,
      fullName: map['full_name'] as String?,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      role: map['role'] as String,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
