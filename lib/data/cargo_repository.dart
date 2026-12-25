import 'package:sqflite/sqflite.dart';

import '../core/app_exception.dart';
import '../core/validators.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';
import '../models/status_history.dart';
import 'app_database.dart';

class CargoRepository {
  const CargoRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  /// Ачаа ба түүний эхний түүхийг нэг transaction-д бичнэ.
  Future<Cargo> create({
    required int ownerId,
    required String trackCode,
    required String description,
  }) async {
    final db = await _appDatabase.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final values = <String, Object?>{
      'owner_id': ownerId,
      'track_code': Validators.normalizeTrackCode(trackCode),
      'description': description.trim(),
      'status': CargoStatus.registered.code,
      'created_at': now,
    };
    try {
      final id = await db.transaction((txn) async {
        final cargoId = await txn.insert('cargos', values);
        await txn.insert('status_history', {
          'cargo_id': cargoId,
          'status': CargoStatus.registered.code,
          'changed_at': now,
        });
        return cargoId;
      });
      return Cargo.fromMap({...values, 'id': id});
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException('Энэ трак код бүртгэлтэй байна');
      }
      rethrow;
    }
  }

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
}
