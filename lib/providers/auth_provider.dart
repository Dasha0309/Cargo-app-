import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../data/session_store.dart';
import '../data/user_repository.dart';
import '../models/app_user.dart';

enum AuthStatus { loading, error, signedOut, signedIn }

/// Хэн нэвтэрсэн байгааг хадгална. Router үүнийг сонсоно.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._users, this._session);

  final UserRepository _users;
  final SessionStore _session;

  AuthStatus _status = AuthStatus.loading;
  AppUser? _user;

  /// Нэвтрэлтийн одоогийн төлөв.
  AuthStatus get status => _status;

  /// Нэвтэрсэн хэрэглэгч. Нэвтрээгүй бол null.
  AppUser? get user => _user;

  /// Апп нээгдэхэд өмнө нэвтэрсэн хэрэглэгчийг сэргээнэ.
  Future<void> restore() async {
    _set(AuthStatus.loading, null);
    try {
      final id = await _session.read();
      // Id байхгүй ч санг нээж үзнэ, ингэснээр сангийн алдаа эхэнд нь мэдэгдэнэ.
      final user = await _users.findById(id ?? 0);
      _set(user == null ? AuthStatus.signedOut : AuthStatus.signedIn, user);
    } catch (e) {
      debugPrint('Нэвтрэлт сэргээхэд алдаа: $e');
      _set(AuthStatus.error, null);
    }
  }

  /// Утас, нууц үгээр нэвтэрнэ.
  Future<void> login(String phone, String password) async {
    final user = await _users.authenticate(phone, password);
    if (user == null) {
      throw const AppException('Утас эсвэл нууц үг буруу байна');
    }
    await _signIn(user);
  }

  /// Шинээр бүртгүүлээд шууд нэвтэрнэ.
  Future<void> register({
    required String name,
    required String phone,
    required String password,
  }) async => _signIn(
    await _users.register(name: name, phone: phone, password: password),
  );

  /// Системээс гарна.
  Future<void> logout() async {
    await _session.clear();
    _set(AuthStatus.signedOut, null);
  }

  /// Нэвтэрснийг утсанд хадгалаад router-т мэдэгдэнэ.
  Future<void> _signIn(AppUser user) async {
    await _session.save(user.id);
    _set(AuthStatus.signedIn, user);
  }

  /// Төлөвөө солиод сонсогчдод мэдэгдэнэ.
  void _set(AuthStatus status, AppUser? user) {
    _status = status;
    _user = user;
    notifyListeners();
  }
}
