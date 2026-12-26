import '../core/cargo_rules.dart';
import '../data/cargo_repository.dart';
import '../models/app_user.dart';
import '../models/cargo.dart';
import '../models/status_history.dart';
import 'load_provider.dart';

/// Нэг ачааны дэлгэрэнгүй мэдээлэл ба төлөвийн түүх.
class CargoDetailProvider extends LoadProvider {
  CargoDetailProvider(this._cargos, this._user, this.cargoId);

  final CargoRepository _cargos;
  final AppUser _user;
  final int cargoId;

  Cargo? _cargo;
  List<StatusHistory> _history = const [];

  /// Ачаа. Уншиж дуусаагүй бол null.
  Cargo? get cargo => _cargo;

  /// Төлөвийн түүх, эхнээсээ дарааллаар.
  List<StatusHistory> get history => _history;

  /// Засах, устгах товч гарах эсэх.
  bool get canModify => _cargo != null && CargoRules.canModify(_user, _cargo!);

  /// Ачаа болон түүхийг нь сангаас уншина.
  @override
  Future<void> fetch() async {
    _cargo = await _cargos.findById(user: _user, cargoId: cargoId);
    _history = await _cargos.findHistory(cargoId);
  }
}
