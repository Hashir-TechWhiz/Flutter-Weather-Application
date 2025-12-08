import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/weather_alert.dart';

class AlertDatabase {
  static final AlertDatabase instance = AlertDatabase._init();
  static Database? _database;

  AlertDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB("alerts.db");
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE alerts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        severity TEXT NOT NULL,
        icon TEXT NOT NULL
      )
    ''');
  }

  Future<int> addAlert(WeatherAlert alert) async {
    final db = await instance.database;
    return db.insert('alerts', alert.toMap());
  }

  Future<List<WeatherAlert>> getAlerts() async {
    final db = await instance.database;
    final result = await db.query('alerts', orderBy: "id DESC");
    return result.map((e) => WeatherAlert.fromMap(e)).toList();
  }

  Future<int> deleteAlert(int id) async {
    final db = await instance.database;
    return db.delete('alerts', where: 'id = ?', whereArgs: [id]);
  }
}
