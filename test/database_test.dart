import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/core/app_exception.dart';
import 'package:cargo_app/data/app_database.dart';
import 'package:cargo_app/data/cargo_repository.dart';
import 'package:cargo_app/data/session_store.dart';
import 'package:cargo_app/data/user_repository.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/cargo_status.dart';
import 'package:cargo_app/providers/auth_provider.dart';
import 'package:cargo_app/providers/customer_cargo_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase appDatabase;
  late UserRepository users;
  late CargoRepository cargos;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    appDatabase = AppDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    users = UserRepository(appDatabase);
    cargos = CargoRepository(appDatabase);
  });

  tearDown(() => appDatabase.close());

  /// Туршилтын хэрэглэгч бүртгэнэ.
  Future<AppUser> registerBat() =>
      users.register(name: 'Бат', phone: '99112233', password: 'secret1');

  test('сан анх үүсэхэд админ бэлэн байна', () async {
    final admin = await users.authenticate(
      AppConfig.adminPhone,
      AppConfig.adminPassword,
    );
    expect(admin?.role, UserRole.admin);
  });

  test('бүртгүүлсэн хүн хэрэглэгч ролетой, нууц үг нь ил биш', () async {
    final user = await registerBat();
    expect(user.role, UserRole.customer);

    final db = await appDatabase.database;
    final row = (await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [user.id],
    )).single;
    expect(row.values, isNot(contains('secret1')));
  });

  test('буруу нууц үгээр нэвтрэхгүй', () async {
    await registerBat();
    expect(await users.authenticate('99112233', 'secret1'), isNotNull);
    expect(await users.authenticate('99112233', 'secret2'), isNull);
  });

  test('утас давхардахгүй', () async {
    await registerBat();
    await expectLater(registerBat(), throwsA(isA<AppException>()));
  });

  test('ачаа нэмэхэд эхний түүх хамт бичигдэнэ', () async {
    final user = await registerBat();
    final cargo = await cargos.create(
      user: user,
      trackCode: 'abcd1234',
      description: 'Гутал',
    );
    expect(cargo.trackCode, 'ABCD1234');

    final saved = await cargos.findByOwner(user.id);
    expect(saved.single.id, cargo.id);
    final history = await cargos.findHistory(cargo.id);
    expect(history.single.status, CargoStatus.registered);
  });

  test('трак код том, жижиг үсгээс үл хамааран давхардахгүй', () async {
    final user = await registerBat();
    Future<void> add(String code) =>
        cargos.create(user: user, trackCode: code, description: 'Гутал');
    await add('ABCD1234');
    await expectLater(add('abcd1234'), throwsA(isA<AppException>()));
  });

  test('эзэнгүй ачааг гадаад түлхүүр хориглоно', () async {
    const ghost = AppUser(
      id: 999,
      name: 'Байхгүй',
      phone: '88112233',
      role: UserRole.customer,
    );
    await expectLater(
      cargos.create(user: ghost, trackCode: 'ABCD1234', description: 'Гутал'),
      throwsA(isA<DatabaseException>()),
    );
  });

  group('засах, устгах', () {
    late AppUser owner;
    late int cargoId;

    setUp(() async {
      owner = await registerBat();
      final cargo = await cargos.create(
        user: owner,
        trackCode: 'ABCD1234',
        description: 'Гутал',
      );
      cargoId = cargo.id;
    });

    test('эзэн нь засаж чадна', () async {
      await cargos.update(
        user: owner,
        cargoId: cargoId,
        trackCode: 'wxyz9876',
        description: 'Цүнх',
      );
      final cargo = await cargos.findById(user: owner, cargoId: cargoId);
      expect(cargo.trackCode, 'WXYZ9876');
      expect(cargo.description, 'Цүнх');
    });

    test('бусдын трак код руу засаж болохгүй', () async {
      await cargos.create(
        user: owner,
        trackCode: 'WXYZ9876',
        description: 'Цүнх',
      );
      await expectLater(
        cargos.update(
          user: owner,
          cargoId: cargoId,
          trackCode: 'WXYZ9876',
          description: 'Гутал',
        ),
        throwsA(isA<AppException>()),
      );
    });

    test('устгахад түүх нь хамт устна', () async {
      await cargos.delete(user: owner, cargoId: cargoId);
      expect(await cargos.findByOwner(owner.id), isEmpty);
      expect(await cargos.findHistory(cargoId), isEmpty);
    });

    test('өөр хэрэглэгч харж, засаж, устгаж чадахгүй', () async {
      final other = await users.register(
        name: 'Сараа',
        phone: '88112233',
        password: 'secret1',
      );
      final denied = throwsA(isA<AppException>());
      await expectLater(cargos.findById(user: other, cargoId: cargoId), denied);
      await expectLater(cargos.delete(user: other, cargoId: cargoId), denied);
      expect(await cargos.findByOwner(other.id), isEmpty);
      expect(await cargos.findByOwner(owner.id), hasLength(1));
    });

    test('«Агуулахад ирсэн» ачааг засаж, устгаж болохгүй', () async {
      final db = await appDatabase.database;
      await db.update('cargos', {'status': 'at_warehouse'});
      final denied = throwsA(isA<AppException>());
      await expectLater(cargos.delete(user: owner, cargoId: cargoId), denied);
      await expectLater(
        cargos.update(
          user: owner,
          cargoId: cargoId,
          trackCode: 'WXYZ9876',
          description: 'Цүнх',
        ),
        denied,
      );
    });

    test('нийт төлбөрт олгосон ачаа орохгүй', () async {
      final db = await appDatabase.database;
      Future<void> add(String code, String status, int? price) async {
        final cargo = await cargos.create(
          user: owner,
          trackCode: code,
          description: 'Гутал',
        );
        await db.update(
          'cargos',
          {
            'status': status,
            'price': price,
            'weight_grams': price == null ? null : 2000,
          },
          where: 'id = ?',
          whereArgs: [cargo.id],
        );
      }

      await add('AAAA1111', 'arrived', 5000);
      await add('BBBB2222', 'in_transit', 3000);
      await add('CCCC3333', 'delivered', 9000);
      final provider = CustomerCargoProvider(cargos, owner);
      await provider.load();
      expect(provider.items, hasLength(4));
      expect(provider.totalDue, 8000);
    });
  });

  group('нэвтрэлт', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    /// Апп дахин нээгдсэнийг дуурайж шинэ provider үүсгэнэ.
    Future<AuthProvider> openApp() async {
      final auth = AuthProvider(users, const SessionStore());
      await auth.restore();
      return auth;
    }

    test('апп дахин нээхэд нэвтэрсэн хэвээр, гарвал мартана', () async {
      final first = await openApp();
      expect(first.status, AuthStatus.signedOut);
      await first.register(name: 'Бат', phone: '99112233', password: 'secret1');

      final second = await openApp();
      expect(second.status, AuthStatus.signedIn);
      expect(second.user?.phone, '99112233');
      await second.logout();

      expect((await openApp()).status, AuthStatus.signedOut);
    });

    test('буруу нууц үгээр нэвтрэхэд алдаа өгнө', () async {
      await registerBat();
      final auth = await openApp();
      await expectLater(
        auth.login('99112233', 'wrong-1'),
        throwsA(isA<AppException>()),
      );
      expect(auth.status, AuthStatus.signedOut);
    });
  });
}
