import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/favorite_city.dart';

class FavoriteCityDB {
  static final FavoriteCityDB instance = FavoriteCityDB._init();
  static Database? _database;

  FavoriteCityDB._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('favorite_cities.db');
    return _database!;
  }

  Future<Database> _initDB(String filename) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filename);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE favorite_cities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        country TEXT NOT NULL,
        temperature REAL NOT NULL,
        weatherIcon TEXT NOT NULL
      )
    ''');
  }

  // Insert
  Future<int> addCity(FavoriteCity city) async {
    final db = await instance.database;
    return await db.insert('favorite_cities', city.toMap());
  }

  // Fetch all
  Future<List<FavoriteCity>> getCities() async {
    final db = await instance.database;
    final result = await db.query('favorite_cities');
    return result.map((e) => FavoriteCity.fromMap(e)).toList();
  }

  // Delete by id
  Future<int> deleteCity(int id) async {
    final db = await instance.database;
    return await db.delete('favorite_cities', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
