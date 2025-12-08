import 'package:flutter/material.dart';
import '../models/favorite_city.dart';
import 'package:weather_application/database/favorite_city_db.dart';

class FavoriteProvider with ChangeNotifier {
  List<FavoriteCity> _cities = [];

  List<FavoriteCity> get cities => _cities;

  Future<void> loadCities() async {
    _cities = await FavoriteCityDB.instance.getCities();
    notifyListeners();
  }

  Future<void> addCity(FavoriteCity city) async {
    await FavoriteCityDB.instance.addCity(city);
    await loadCities();
  }

  Future<void> removeCity(int id) async {
    await FavoriteCityDB.instance.deleteCity(id);
    await loadCities();
  }

  bool isFavorite(String cityName) {
    return _cities.any(
      (city) => city.name.toLowerCase() == cityName.toLowerCase(),
    );
  }
}
