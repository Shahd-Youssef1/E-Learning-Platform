class UserModel {
  final String id;
  final String name;
  final String email;
  final bool isPro;
  final String? image;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.isPro,
    this.image,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      name: (json['name'] ?? json['full_name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      isPro: (json['is_pro'] ?? json['isPro'] ?? false) as bool,
      image: json['image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'is_pro': isPro,
      'image': image,
    };
  }
}
