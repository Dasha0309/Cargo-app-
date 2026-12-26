enum UserRole { customer, admin }

/// Хэрэглэгчийн мэдээлэл. Нууц үг энд байхгүй.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  /// Сангийн мөрөөс хэрэглэгч үүсгэнэ.
  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id']! as int,
    name: map['name']! as String,
    phone: map['phone']! as String,
    role: UserRole.values.byName(map['role']! as String),
  );

  final int id;
  final String name;
  final String phone;
  final UserRole role;

  /// Админ мөн эсэх.
  bool get isAdmin => role == UserRole.admin;
}
