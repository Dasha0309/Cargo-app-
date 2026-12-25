import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/core/app_exception.dart';
import 'package:cargo_app/data/app_database.dart';
import 'package:cargo_app/data/cargo_repository.dart';
import 'package:cargo_app/data/user_repository.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/cargo_status.dart';
import 'package:flutter_test/flutter_test.dart';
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
      ownerId: user.id,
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
        cargos.create(ownerId: user.id, trackCode: code, description: 'Гутал');
    await add('ABCD1234');
    await expectLater(add('abcd1234'), throwsA(isA<AppException>()));
  });

  test('эзэнгүй ачааг гадаад түлхүүр хориглоно', () async {
    await expectLater(
      cargos.create(ownerId: 999, trackCode: 'ABCD1234', description: 'Гутал'),
      throwsA(isA<DatabaseException>()),
    );
  });
}
