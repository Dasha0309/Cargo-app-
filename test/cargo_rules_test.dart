import 'package:cargo_app/core/app_exception.dart';
import 'package:cargo_app/core/cargo_rules.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/cargo.dart';
import 'package:cargo_app/models/cargo_status.dart';
import 'package:flutter_test/flutter_test.dart';

const admin = AppUser(
  id: 1,
  name: 'Админ',
  phone: '99000000',
  role: UserRole.admin,
);
const owner = AppUser(
  id: 2,
  name: 'Бат',
  phone: '99112233',
  role: UserRole.customer,
);
const stranger = AppUser(
  id: 3,
  name: 'Сараа',
  phone: '88112233',
  role: UserRole.customer,
);

/// Тестэд ашиглах ачаа үүсгэнэ.
Cargo cargo(CargoStatus status, {int? weightGrams}) => Cargo(
  id: 1,
  ownerId: owner.id,
  trackCode: 'ABCD1234',
  description: 'Гутал',
  status: status,
  weightGrams: weightGrams,
  createdAt: DateTime(2026),
);

final throwsAppException = throwsA(isA<AppException>());

void main() {
  test('төлөвийн дараалал зөв', () {
    expect(CargoStatus.registered.next, CargoStatus.atWarehouse);
    expect(CargoStatus.atWarehouse.next, CargoStatus.inTransit);
    expect(CargoStatus.inTransit.next, CargoStatus.arrived);
    expect(CargoStatus.arrived.next, CargoStatus.delivered);
    expect(CargoStatus.delivered.next, isNull);
  });

  test('төлөвийг зөвхөн нэг алхам урагшлуулна', () {
    // Бүх боломжит хослолоос зөвхөн дараагийн алхам зөвшөөрөгдөнө.
    for (final from in CargoStatus.values) {
      for (final to in CargoStatus.values) {
        void check() => CargoRules.checkTransition(
          admin,
          cargo(from, weightGrams: 1000),
          to,
        );
        expect(
          check,
          to.index == from.index + 1 ? returnsNormally : throwsAppException,
          reason: '${from.label} → ${to.label}',
        );
      }
    }
  });

  test('жингүй ачааг «Тээвэрлэж байна» болгохгүй', () {
    expect(
      () => CargoRules.checkTransition(
        admin,
        cargo(CargoStatus.atWarehouse),
        CargoStatus.inTransit,
      ),
      throwsAppException,
    );
  });

  test('жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ', () {
    for (final status in CargoStatus.values) {
      expect(
        () => CargoRules.checkSetWeight(admin, cargo(status), 2500),
        status == CargoStatus.atWarehouse
            ? returnsNormally
            : throwsAppException,
        reason: status.label,
      );
    }
  });

  test('хэрэглэгч жин бүртгэх, төлөв солих эрхгүй', () {
    expect(
      () => CargoRules.checkSetWeight(
        owner,
        cargo(CargoStatus.atWarehouse),
        2500,
      ),
      throwsAppException,
    );
    expect(
      () => CargoRules.checkTransition(
        owner,
        cargo(CargoStatus.registered),
        CargoStatus.atWarehouse,
      ),
      throwsAppException,
    );
  });

  test('зөвхөн эзэн нь «Бүртгүүлсэн» төлөвт засаж, устгана', () {
    final registered = cargo(CargoStatus.registered);
    expect(CargoRules.canModify(owner, registered), isTrue);
    expect(CargoRules.canModify(stranger, registered), isFalse);
    expect(CargoRules.canModify(admin, registered), isFalse);
    expect(
      () => CargoRules.checkModify(owner, cargo(CargoStatus.atWarehouse)),
      throwsAppException,
    );
  });

  test('хэрэглэгч бусдын ачааг харахгүй, админ бүгдийг харна', () {
    final item = cargo(CargoStatus.registered);
    expect(CargoRules.canView(owner, item), isTrue);
    expect(CargoRules.canView(stranger, item), isFalse);
    expect(CargoRules.canView(admin, item), isTrue);
  });
}
