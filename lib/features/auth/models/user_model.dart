enum UserRole { admin, secretary, member }

class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final UserRole role;
  final bool isActive;
  final String? avatarUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.role,
    this.isActive = false,
    this.avatarUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role.toString().split('.').last,
      'isActive': isActive,
      'avatarUrl': avatarUrl,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.toString().split('.').last == map['role'],
        orElse: () => UserRole.member,
      ),
      isActive: map['isActive'] ?? false,
      avatarUrl: map['avatarUrl'],
    );
  }
}
