import 'package:sqflite/sqflite.dart';
import '../models/favorite_city.dart';
import '../database/app_database.dart';

class FavoriteCityLocal {
  static final FavoriteCityLocal instance = FavoriteCityLocal._init();
  FavoriteCityLocal._init();

  Future<Database> get _db async => await AppDatabase.instance.database;

  Future<int> addCity(FavoriteCity city) async {
    final db = await _db;
    return db.insert('favorite_cities', city.toMap());
  }

  Future<List<FavoriteCity>> getCities() async {
    final db = await _db;
    final result = await db.query('favorite_cities');
    return result.map((e) => FavoriteCity.fromMap(e)).toList();
  }

  Future<int> deleteCity(int id) async {
    final db = await _db;
    return db.delete('favorite_cities', where: 'id = ?', whereArgs: [id]);
  }
}
