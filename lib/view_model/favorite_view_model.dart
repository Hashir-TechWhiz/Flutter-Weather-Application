import 'package:flutter/material.dart';

import '../data/datasources/favorite_city_local.dart';
import '../data/models/favorite_city.dart';

class FavoriteViewModel extends ChangeNotifier {
  List<FavoriteCity> _cities = [];

  List<FavoriteCity> get cities => _cities;

  FavoriteViewModel() {
    loadCities();
  }

  Future<void> loadCities() async {
    _cities = await FavoriteCityLocal.instance.getCities();
    notifyListeners();
  }

  Future<void> addCity(FavoriteCity city) async {
    await FavoriteCityLocal.instance.addCity(city);
    await loadCities();
  }

  Future<void> removeCity(int id) async {
    await FavoriteCityLocal.instance.deleteCity(id);
    await loadCities();
  }

  bool isFavorite(String cityName) {
    return _cities.any(
      (city) => city.name.toLowerCase() == cityName.toLowerCase(),
    );
  }
}
