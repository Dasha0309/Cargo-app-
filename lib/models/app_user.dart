enum UserRole { customer, admin }

/// Системийн хэрэглэгч. Нууц үгийн hash-ийг зориуд агуулахгүй.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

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

  bool get isAdmin => role == UserRole.admin;
}
