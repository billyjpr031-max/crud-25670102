import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/batik.dart';
import 'seed_batik.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _database;

  Future<Database> get database async {
    try {
      return await (_database ??= _openDatabase());
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<Database> _openDatabase() async {
    final dbPath = path.join(await getDatabasesPath(), 'batik_nusantara_final.db');
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE batik (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        origin TEXT NOT NULL,
        description TEXT NOT NULL,
        philosophy TEXT NOT NULL,
        image TEXT NOT NULL DEFAULT '',
        image_bytes BLOB,
        technique TEXT NOT NULL,
        fabric TEXT NOT NULL,
        price_per_meter INTEGER NOT NULL CHECK (price_per_meter > 0)
      )
    ''');

    final batch = db.batch();
    for (final batik in seedBatiks) {
      batch.insert('batik', batik.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<int> insertBatik(Batik batik) async {
    final db = await database;
    return db.insert('batik', batik.toMap());
  }

  Future<List<Batik>> getAllBatik() async {
    final db = await database;
    final rows = await db.query('batik', orderBy: 'id ASC');
    return rows.map(Batik.fromMap).toList();
  }

  Future<int> updateBatik(Batik batik) async {
    final db = await database;
    return db.update(
      'batik',
      batik.toMap(),
      where: 'id = ?',
      whereArgs: [batik.id],
    );
  }

  Future<int> deleteBatik(int id) async {
    final db = await database;
    return db.delete('batik', where: 'id = ?', whereArgs: [id]);
  }
}
