import '../models/app_user.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';
import 'app_config.dart';
import 'app_exception.dart';

/// Ачаатай холбоотой системийн дүрэм ба эрхийн шалгалт.
///
/// UI болон өгөгдлийн сангаас хамаарахгүй тул тусад нь тестлэгдэнэ.
class CargoRules {
  const CargoRules._();

  static bool canView(AppUser user, Cargo cargo) =>
      user.isAdmin || cargo.ownerId == user.id;

  /// Засах, устгах: зөвхөн эзэн нь, зөвхөн «Бүртгүүлсэн» төлөвт.
  static bool canModify(AppUser user, Cargo cargo) =>
      !user.isAdmin &&
      cargo.ownerId == user.id &&
      cargo.status == CargoStatus.registered;

  static void checkModify(AppUser user, Cargo cargo) {
    if (user.isAdmin || cargo.ownerId != user.id) {
      throw const AppException('Зөвхөн өөрийн ачааг засах, устгах боломжтой');
    }
    if (cargo.status != CargoStatus.registered) {
      throw const AppException(
        'Зөвхөн «Бүртгүүлсэн» төлөвт засах, устгах боломжтой',
      );
    }
  }

  static void checkSetWeight(AppUser user, Cargo cargo, int weightGrams) {
    _checkAdmin(user);
    if (cargo.status != CargoStatus.atWarehouse) {
      throw const AppException('Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ');
    }
    if (weightGrams <= 0 || weightGrams > AppConfig.maxWeightGrams) {
      throw const AppException('Жин 0-ээс их, 1000 кг хүртэл байна');
    }
  }

  /// [target] руу шилжиж болохгүй бол [AppException] шиднэ.
  static void checkTransition(AppUser user, Cargo cargo, CargoStatus target) {
    _checkAdmin(user);
    if (cargo.status.next == null) {
      throw const AppException('Ачаа аль хэдийн олгогдсон');
    }
    if (target != cargo.status.next) {
      throw const AppException('Төлөвийг зөвхөн нэг алхам урагшлуулна');
    }
    if (target == CargoStatus.inTransit && cargo.weightGrams == null) {
      throw const AppException('Эхлээд ачааны жинг бүртгэнэ үү');
    }
  }

  static void _checkAdmin(AppUser user) {
    if (!user.isAdmin) {
      throw const AppException('Энэ үйлдлийг зөвхөн админ хийнэ');
    }
  }
}
