import '../data/cargo_repository.dart';
import '../models/app_user.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';
import 'load_provider.dart';

/// Нэвтэрсэн хэрэглэгчийн ачааны жагсаалт.
class CustomerCargoProvider extends LoadProvider {
  CustomerCargoProvider(this._cargos, this._user);

  final CargoRepository _cargos;
  final AppUser _user;

  List<Cargo> _items = const [];

  /// Хэрэглэгчийн ачаанууд.
  List<Cargo> get items => _items;

  /// Олгогдоогүй ачаануудын нийт төлбөр. Жинлээгүй ачааг 0 гэж тооцно.
  int get totalDue => _items
      .where((cargo) => cargo.status != CargoStatus.delivered)
      .fold(0, (sum, cargo) => sum + (cargo.price ?? 0));

  /// Өөрийн ачаануудыг сангаас уншина.
  @override
  Future<void> fetch() async => _items = await _cargos.findByOwner(_user.id);

  /// Ачаа нэмээд жагсаалтаа шинэчилнэ.
  Future<void> add(String trackCode, String description) async {
    await _cargos.create(
      user: _user,
      trackCode: trackCode,
      description: description,
    );
    await load();
  }

  /// Ачааг засаад жагсаалтаа шинэчилнэ.
  Future<void> edit(int cargoId, String trackCode, String description) async {
    await _cargos.update(
      user: _user,
      cargoId: cargoId,
      trackCode: trackCode,
      description: description,
    );
    await load();
  }

  /// Ачааг устгаад жагсаалтаа шинэчилнэ.
  Future<void> remove(int cargoId) async {
    await _cargos.delete(user: _user, cargoId: cargoId);
    await load();
  }
}
