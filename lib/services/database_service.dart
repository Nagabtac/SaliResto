import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

/// Singleton SQLite database helper for SaLi Resto.
///
/// Tables:
///   • users   – registered accounts
///   • reviews – restaurant reviews (indexed by restaurant_id)
class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  static Database? _db;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  // ────────────────────────────────────────────────────────────
  // Init
  // ────────────────────────────────────────────────────────────

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'sali_resto.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        email         TEXT PRIMARY KEY,
        password      TEXT NOT NULL,
        name          TEXT NOT NULL,
        registered_at TEXT NOT NULL
      )
    ''');

    // Reviews table
    await db.execute('''
      CREATE TABLE reviews (
        id            TEXT PRIMARY KEY,
        restaurant_id TEXT NOT NULL,
        user_name     TEXT NOT NULL,
        user_email    TEXT NOT NULL,
        rating        INTEGER NOT NULL,
        comment       TEXT NOT NULL,
        created_at    TEXT NOT NULL
      )
    ''');

    // Index for fast per-restaurant queries
    await db.execute('''
      CREATE INDEX idx_reviews_restaurant
      ON reviews(restaurant_id)
    ''');
  }
}
