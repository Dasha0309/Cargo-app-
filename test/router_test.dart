import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/providers/auth_provider.dart';
import 'package:cargo_app/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

const admin = AppUser(
  id: 1,
  name: 'Админ',
  phone: '99000000',
  role: UserRole.admin,
);
const customer = AppUser(
  id: 2,
  name: 'Бат',
  phone: '99112233',
  role: UserRole.customer,
);

void main() {
  test('нэвтрээгүй хүн зөвхөн нэвтрэх, бүртгүүлэх дэлгэцэд орно', () {
    String? go(String path) => redirectFor(AuthStatus.signedOut, null, path);
    expect(go('/login'), isNull);
    expect(go('/register'), isNull);
    expect(go('/'), '/login');
    expect(go('/customer'), '/login');
    expect(go('/admin'), '/login');
  });

  test('хэрэглэгчийг админы замаас буцаана', () {
    String? go(String path) => redirectFor(AuthStatus.signedIn, customer, path);
    expect(go('/admin'), '/customer');
    expect(go('/admin/cargo/1'), '/customer');
    expect(go('/login'), '/customer');
    expect(go('/customer'), isNull);
    expect(go('/customer/cargo/1/edit'), isNull);
    expect(go('/customerx'), '/customer');
  });

  test('админыг хэрэглэгчийн замаас буцаана', () {
    String? go(String path) => redirectFor(AuthStatus.signedIn, admin, path);
    expect(go('/customer/new'), '/admin');
    expect(go('/admin'), isNull);
  });

  test('нэвтрэлт шалгаж дуустал эхний дэлгэцэд хүлээнэ', () {
    expect(redirectFor(AuthStatus.loading, null, '/admin'), '/');
    expect(redirectFor(AuthStatus.loading, null, '/'), isNull);
  });
}
