import 'package:cargo_app/app.dart';
import 'package:cargo_app/core/app_exception.dart';
import 'package:cargo_app/data/cargo_repository.dart';
import 'package:cargo_app/data/user_repository.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/cargo.dart';
import 'package:cargo_app/models/cargo_status.dart';
import 'package:cargo_app/models/status_history.dart';
import 'package:cargo_app/screens/customer/customer_home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const customer = AppUser(
  id: 2,
  name: 'Бат',
  phone: '99112233',
  role: UserRole.customer,
);

/// Сангүйгээр дэлгэц шалгах хэрэглэгчийн repository.
class FakeUsers implements UserRepository {
  bool isBroken = false;

  /// Зөвхөн Батыг таньна.
  @override
  Future<AppUser?> authenticate(String phone, String password) async =>
      phone == customer.phone && password == 'secret1' ? customer : null;

  /// Бат эсвэл null буцаана. isBroken үед сан эвдэрснийг дуурайна.
  @override
  Future<AppUser?> findById(int id) async {
    if (isBroken) throw Exception('сан нээгдсэнгүй');
    return id == customer.id ? customer : null;
  }

  /// Утас үргэлж давхардсан гэж хариулна.
  @override
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async => throw const AppException('Энэ утас бүртгэлтэй байна');
}

/// Ачааг санах ойд хадгалдаг repository.
class FakeCargos implements CargoRepository {
  final List<Cargo> items = [];

  /// Жагсаалтад нэмнэ.
  @override
  Future<Cargo> create({
    required AppUser user,
    required String trackCode,
    required String description,
  }) async {
    final cargo = _cargo(items.length + 1, trackCode, description);
    items.add(cargo);
    return cargo;
  }

  /// Ижил id-тай ачааг шинээр солино.
  @override
  Future<void> update({
    required AppUser user,
    required int cargoId,
    required String trackCode,
    required String description,
  }) async => items[items.indexWhere((cargo) => cargo.id == cargoId)] = _cargo(
    cargoId,
    trackCode,
    description,
  );

  /// Жагсаалтаас хасна.
  @override
  Future<void> delete({required AppUser user, required int cargoId}) async =>
      items.removeWhere((cargo) => cargo.id == cargoId);

  /// Id-аар олно.
  @override
  Future<Cargo> findById({required AppUser user, required int cargoId}) async =>
      items.firstWhere((cargo) => cargo.id == cargoId);

  /// Бүх ачааг буцаана.
  @override
  Future<List<Cargo>> findByOwner(int ownerId) async => [...items];

  /// Ганц «Бүртгүүлсэн» түүхтэй.
  @override
  Future<List<StatusHistory>> findHistory(int cargoId) async => [
    StatusHistory(
      cargoId: cargoId,
      status: CargoStatus.registered,
      changedAt: DateTime(2026, 12, 26, 9, 5),
    ),
  ];

  /// Туршилтын ачаа үүсгэнэ.
  Cargo _cargo(int id, String trackCode, String description) => Cargo(
    id: id,
    ownerId: customer.id,
    trackCode: trackCode,
    description: description,
    status: CargoStatus.registered,
    createdAt: DateTime(2026, 12, 26),
  );
}

void main() {
  late FakeUsers users;
  late FakeCargos cargos;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    users = FakeUsers();
    cargos = FakeCargos();
  });

  /// Аппыг нээгээд эхний дэлгэц гарахыг хүлээнэ.
  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(CargoApp(users: users, cargos: cargos));
    await tester.pumpAndSettle();
  }

  /// Нэртэй талбарт текст бичнэ.
  Future<void> fill(WidgetTester tester, String label, String text) =>
      tester.enterText(find.widgetWithText(TextFormField, label), text);

  /// Бичигтэй товч дараад дуустал хүлээнэ.
  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('буруу нууц үгэнд алдаа харуулна', (tester) async {
    await openApp(tester);
    await fill(tester, 'Утас', '99112233');
    await fill(tester, 'Нууц үг', 'wrong-1');
    await press(tester, find.widgetWithText(FilledButton, 'Нэвтрэх'));
    expect(find.text('Утас эсвэл нууц үг буруу байна'), findsOneWidget);
  });

  testWidgets('давхар утсаар бүртгүүлэхэд алдаа харуулна', (tester) async {
    await openApp(tester);
    await press(tester, find.text('Шинээр бүртгүүлэх'));
    await fill(tester, 'Нэр', 'Бат');
    await fill(tester, 'Утас', '99112233');
    await fill(tester, 'Нууц үг', 'secret1');
    await fill(tester, 'Нууц үг давтах', 'secret2');
    final submit = find.widgetWithText(FilledButton, 'Бүртгүүлэх');
    await press(tester, submit);
    expect(find.text('Нууц үг таарахгүй байна'), findsOneWidget);

    await fill(tester, 'Нууц үг давтах', 'secret1');
    await press(tester, submit);
    expect(find.text('Энэ утас бүртгэлтэй байна'), findsOneWidget);
  });

  testWidgets('сан нээгдэхгүй бол алдаа харуулж, дахин оролдоно', (
    tester,
  ) async {
    users.isBroken = true;
    await openApp(tester);
    expect(find.text('Өгөгдлийн сан нээж чадсангүй'), findsOneWidget);
    users.isBroken = false;
    await press(tester, find.text('Дахин оролдох'));
    expect(find.widgetWithText(FilledButton, 'Нэвтрэх'), findsOneWidget);
  });

  testWidgets('хэрэглэгч админы зам руу шууд ороход буцаана', (tester) async {
    SharedPreferences.setMockInitialValues({'user_id': customer.id});
    await openApp(tester);
    GoRouter.of(tester.element(find.byType(CustomerHomeScreen))).go('/admin');
    await tester.pumpAndSettle();
    expect(find.text('Сайн уу, Бат'), findsOneWidget);
    expect(find.text('Админ'), findsNothing);
  });

  testWidgets('ачаа нэмж, засаж, устгаад гарна', (tester) async {
    SharedPreferences.setMockInitialValues({'user_id': customer.id});
    await openApp(tester);
    expect(find.text('Ачаа бүртгээгүй байна'), findsOneWidget);

    await press(tester, find.text('Ачаа нэмэх'));
    final save = find.widgetWithText(FilledButton, 'Хадгалах');
    await fill(tester, 'Трак код', 'abc');
    await press(tester, save);
    expect(find.textContaining('Трак код 8–20'), findsOneWidget);

    await fill(tester, 'Трак код', 'abcd1234');
    await fill(tester, 'Барааны тайлбар', 'Гутал');
    await press(tester, save);
    expect(find.text('ABCD1234'), findsOneWidget);
    expect(find.text('Бүртгүүлсэн'), findsOneWidget);

    await press(tester, find.text('ABCD1234'));
    expect(find.text('2026.12.26 09:05'), findsOneWidget);
    await press(tester, find.byTooltip('Засах'));
    await fill(tester, 'Барааны тайлбар', 'Цүнх');
    await press(tester, save);
    expect(find.text('Цүнх'), findsOneWidget);

    await press(tester, find.byTooltip('Устгах'));
    await press(tester, find.text('Болих'));
    expect(cargos.items, hasLength(1));
    await press(tester, find.byTooltip('Устгах'));
    await press(tester, find.widgetWithText(FilledButton, 'Устгах'));
    expect(find.text('Ачаа бүртгээгүй байна'), findsOneWidget);

    await press(tester, find.byTooltip('Гарах'));
    expect(find.widgetWithText(FilledButton, 'Нэвтрэх'), findsOneWidget);
  });
}
