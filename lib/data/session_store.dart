import 'package:shared_preferences/shared_preferences.dart';

/// Хэн нэвтэрсэн байгааг утсанд хадгална. Зөвхөн id-г нь, нууц үг биш.
class SessionStore {
  const SessionStore();

  static const _key = 'user_id';

  /// Хадгалсан хэрэглэгчийн id-г уншина. Нэвтрээгүй бол null.
  Future<int?> read() async =>
      (await SharedPreferences.getInstance()).getInt(_key);

  /// Нэвтэрсэн хэрэглэгчийн id-г хадгална.
  Future<void> save(int userId) async =>
      (await SharedPreferences.getInstance()).setInt(_key, userId);

  /// Гарах үед хадгалсан id-г устгана.
  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}
