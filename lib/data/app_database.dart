import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/app_config.dart';
import '../core/password_hasher.dart';

/// SQLite санг нээж, анх үүсэхэд хүснэгт болон туршилтын админыг үүсгэнэ.
class AppDatabase {
  /// Тестэд [factory], [path]-аар санах ойн сан дамжуулна.
  AppDatabase({this.factory, this.path});

  static const int _version = 1;

  final DatabaseFactory? factory;
  final String? path;
  Database? _database;

  Future<Database> get database async => _database ??= await _open();

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<Database> _open() async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath =
        path ?? p.join(await dbFactory.getDatabasesPath(), 'cargo.db');
    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _version,
        // SQLite гадаад түлхүүрийг анхдагчаар шалгадаггүй.
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
      ),
    );
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        role TEXT NOT NULL CHECK (role IN ('customer', 'admin')),
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE cargos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner_id INTEGER NOT NULL REFERENCES users (id),
        track_code TEXT NOT NULL UNIQUE,
        description TEXT NOT NULL,
        status TEXT NOT NULL CHECK (status IN (
          'registered', 'at_warehouse', 'in_transit', 'arrived', 'delivered'
        )),
        weight_grams INTEGER CHECK (weight_grams BETWEEN 1 AND 1000000),
        price INTEGER CHECK (price >= 3000),
        created_at INTEGER NOT NULL,
        CHECK (
          weight_grams IS NOT NULL OR status IN ('registered', 'at_warehouse')
        )
      )
    ''');
    await db.execute('''
      CREATE TABLE status_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cargo_id INTEGER NOT NULL REFERENCES cargos (id) ON DELETE CASCADE,
        status TEXT NOT NULL,
        changed_at INTEGER NOT NULL,
        UNIQUE (cargo_id, status)
      )
    ''');
    await db.execute('CREATE INDEX idx_cargos_owner ON cargos (owner_id)');
    await db.execute('CREATE INDEX idx_cargos_status ON cargos (status)');

    final salt = PasswordHasher.newSalt();
    await db.insert('users', {
      'name': AppConfig.adminName,
      'phone': AppConfig.adminPhone,
      'password_hash': await PasswordHasher.hash(AppConfig.adminPassword, salt),
      'password_salt': salt,
      'role': 'admin',
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }
}
