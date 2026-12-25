import 'package:sqflite/sqflite.dart';

import '../core/app_exception.dart';
import '../core/password_hasher.dart';
import '../models/app_user.dart';
import 'app_database.dart';

class UserRepository {
  const UserRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  /// Аппаас бүртгүүлсэн хүн үргэлж «Хэрэглэгч» ролетой.
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final db = await _appDatabase.database;
    final salt = PasswordHasher.newSalt();
    final hash = await PasswordHasher.hash(password, salt);
    try {
      final id = await db.insert('users', {
        'name': name.trim(),
        'phone': phone.trim(),
        'password_hash': hash,
        'password_salt': salt,
        'role': UserRole.customer.name,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
      return AppUser(
        id: id,
        name: name.trim(),
        phone: phone.trim(),
        role: UserRole.customer,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException('Энэ утас бүртгэлтэй байна');
      }
      rethrow;
    }
  }

  /// Утас, нууц үг таарвал хэрэглэгчийг, үгүй бол null буцаана.
  Future<AppUser?> authenticate(String phone, String password) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone.trim()],
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    final matches = await PasswordHasher.verify(
      password,
      salt: row['password_salt']! as String,
      expectedHash: row['password_hash']! as String,
    );
    return matches ? AppUser.fromMap(row) : null;
  }
}
