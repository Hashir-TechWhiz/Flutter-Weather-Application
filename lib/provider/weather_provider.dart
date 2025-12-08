import 'package:flutter/material.dart';

class WeatherProvider extends ChangeNotifier {
  String _city = "Kandy";
  List<dynamic> _forecast = [];

  String get city => _city;
  List<dynamic> get forecast => _forecast;

  void updateWeather(String newCity, List<dynamic> newForecast) {
    _city = newCity;
    _forecast = newForecast;
    notifyListeners();
  }
}
