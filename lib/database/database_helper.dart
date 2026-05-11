import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/goat.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('goat_manager.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE goats(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tagNumber TEXT UNIQUE,
        name TEXT,
        gender TEXT,
        breed TEXT,
        birthDate TEXT,
        weight REAL,
        lastDeworming TEXT,
        lastVaccine TEXT,
        matingDate TEXT,
        notes TEXT
      )
    ''');
  }

  Future<int> insertGoat(Goat goat) async {
    final db = await database;
    return await db.insert('goats', goat.toMap());
  }

  Future<List<Goat>> getAllGoats() async {
    final db = await database;
    final result = await db.query('goats', orderBy: 'name ASC');
    return result.map((json) => Goat.fromMap(json)).toList();
  }

  Future<int> updateGoat(Goat goat) async {
    final db = await database;
    return await db.update(
      'goats',
      goat.toMap(),
      where: 'id = ?',
      whereArgs: [goat.id],
    );
  }

  Future<int> deleteGoat(int id) async {
    final db = await database;
    return await db.delete(
      'goats',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}