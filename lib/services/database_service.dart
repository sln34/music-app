import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/track.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'music_app.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            artist TEXT NOT NULL,
            album TEXT,
            imageUrl TEXT,
            lastFmUrl TEXT,
            mood TEXT,
            addedAt INTEGER NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<void> insertFavorite(Track track) async {
    final db = await _database;
    await db.insert(
      'favorites',
      track.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavorite(String id) async {
    final db = await _database;
    await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearFavorites() async {
    final db = await _database;
    await db.delete('favorites');
  }

  Future<List<Track>> getAllFavorites() async {
    final db = await _database;
    final rows = await db.query('favorites', orderBy: 'addedAt DESC');
    return rows.map(Track.fromDbMap).toList();
  }
}
