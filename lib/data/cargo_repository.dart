import 'package:sqflite/sqflite.dart';

import '../core/app_exception.dart';
import '../core/cargo_rules.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';
import '../models/status_history.dart';
import 'app_database.dart';

/// cargos, status_history хүснэгттэй ажиллана.
class CargoRepository {
  const CargoRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  /// Ачаа нэмнэ. Эхний түүхийг нь хамт, нэг transaction-д бичнэ.
  Future<Cargo> create({
    required AppUser user,
    required String trackCode,
    required String description,
  }) async {
    CargoRules.checkCreate(user);
    final db = await _appDatabase.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final values = <String, Object?>{
      'owner_id': user.id,
      'track_code': Validators.normalizeTrackCode(trackCode),
      'description': description.trim(),
      'status': CargoStatus.registered.code,
      'created_at': now,
    };
    final id = await _checkDuplicate(
      () => db.transaction((txn) async {
        final cargoId = await txn.insert('cargos', values);
        await txn.insert('status_history', {
          'cargo_id': cargoId,
          'status': CargoStatus.registered.code,
          'changed_at': now,
        });
        return cargoId;
      }),
    );
    return Cargo.fromMap({...values, 'id': id});
  }

  /// Трак код, тайлбарыг засна. Эрх, төлөвийг сангаас дахин шалгана.
  Future<void> update({
    required AppUser user,
    required int cargoId,
    required String trackCode,
    required String description,
  }) async {
    final db = await _appDatabase.database;
    await _checkDuplicate(
      () => db.transaction((txn) async {
        CargoRules.checkModify(user, await _get(txn, user, cargoId));
        await txn.update(
          'cargos',
          {
            'track_code': Validators.normalizeTrackCode(trackCode),
            'description': description.trim(),
          },
          where: 'id = ?',
          whereArgs: [cargoId],
        );
      }),
    );
  }

  /// Ачааг устгана. Түүх нь хамт устна (ON DELETE CASCADE).
  Future<void> delete({required AppUser user, required int cargoId}) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      CargoRules.checkModify(user, await _get(txn, user, cargoId));
      await txn.delete('cargos', where: 'id = ?', whereArgs: [cargoId]);
    });
  }

  /// Нэг ачааг авна. Бусдын ачаа бол алдаа өгнө.
  Future<Cargo> findById({required AppUser user, required int cargoId}) async =>
      _get(await _appDatabase.database, user, cargoId);

  /// Нэг хэрэглэгчийн ачаануудыг шинээс нь эхлэн авна.
  Future<List<Cargo>> findByOwner(int ownerId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'cargos',
      where: 'owner_id = ?',
      whereArgs: [ownerId],
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(Cargo.fromMap).toList();
  }

  /// Ачааны төлөвийн түүхийг дарааллаар нь авна.
  Future<List<StatusHistory>> findHistory(int cargoId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'status_history',
      where: 'cargo_id = ?',
      whereArgs: [cargoId],
      orderBy: 'id',
    );
    return rows.map(StatusHistory.fromMap).toList();
  }

  /// Ачааг олж, харах эрхтэй эсэхийг шалгана.
  Future<Cargo> _get(DatabaseExecutor db, AppUser user, int cargoId) async {
    final rows = await db.query(
      'cargos',
      where: 'id = ?',
      whereArgs: [cargoId],
    );
    final cargo = rows.isEmpty ? null : Cargo.fromMap(rows.single);
    if (cargo == null || !CargoRules.canView(user, cargo)) {
      throw const AppException('Ачаа олдсонгүй');
    }
    return cargo;
  }

  /// Трак код давхардвал ойлгомжтой алдаа болгоно.
  Future<T> _checkDuplicate<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException('Энэ трак код бүртгэлтэй байна');
      }
      rethrow;
    }
  }
}
