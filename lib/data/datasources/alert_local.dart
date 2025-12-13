import 'package:sqflite/sqflite.dart';
import '../models/weather_alert.dart';
import '../database/app_database.dart';

class AlertLocal {
  static final AlertLocal instance = AlertLocal._init();
  AlertLocal._init();

  Future<Database> get _db async => await AppDatabase.instance.database;

  Future<int> addAlert(WeatherAlert alert) async {
    final db = await _db;
    return db.insert('alerts', alert.toMap());
  }

  Future<List<WeatherAlert>> getAlerts() async {
    final db = await _db;
    final result = await db.query('alerts', orderBy: 'id DESC');
    return result.map((e) => WeatherAlert.fromMap(e)).toList();
  }

  Future<int> deleteAlert(int id) async {
    final db = await _db;
    return db.delete('alerts', where: 'id = ?', whereArgs: [id]);
  }
}
