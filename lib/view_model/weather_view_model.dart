import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import '../data/services/api_service.dart';

class WeatherViewModel extends ChangeNotifier {
  final WeatherApiService _api = WeatherApiService();

  String _city = "Kandy";
  String _country = "Sri Lanka";

  bool _loading = false;

  Map<String, dynamic> _current = {};
  List<dynamic> _forecast = [];

  bool _forecastLoading = false;
  List<dynamic> _rawForecast = [];

  // Getters
  String get city => _city;
  String get country => _country;
  String? _error;
  String? get error => _error;

  bool get isLoading => _loading;

  Map<String, dynamic> get current => _current;
  List<dynamic> get forecast => _forecast;

  bool get forecastLoading => _forecastLoading;
  List<dynamic> get rawForecast => _rawForecast;

  // Fetch Weather
  Future<void> fetchWeather(String query) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final geo = await _api.searchCity(query);

      if (geo.isEmpty) {
        _error = "City not found";
        _loading = false;
        notifyListeners();
        return;
      }

      _city = geo[0]["name"];
      _country = geo[0]["country"] ?? "";

      final cw = await _api.getCurrentWeather(query);
      final fc = await _api.getForecast(query);

      _current = cw;
      _forecast = fc;
    } catch (_) {
      _current = {};
      _forecast = [];
      _error = "Failed to fetch weather";
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // Today Max Temp
  double? todayMax() {
    if (_forecast.isEmpty) return null;

    final now = DateTime.now();

    final temps = _forecast
        .where((f) {
          final dt = DateTime.fromMillisecondsSinceEpoch(f["dt"] * 1000);
          return dt.day == now.day &&
              dt.month == now.month &&
              dt.year == now.year;
        })
        .map((f) => f["main"]["temp"])
        .cast<num>()
        .toList();

    if (temps.isEmpty) return null;

    temps.sort();
    return temps.last.toDouble();
  }

  // Today Min Temp
  double? todayMin() {
    if (_forecast.isEmpty) return null;

    final now = DateTime.now();

    final temps = _forecast
        .where((f) {
          final dt = DateTime.fromMillisecondsSinceEpoch(f["dt"] * 1000);
          return dt.day == now.day &&
              dt.month == now.month &&
              dt.year == now.year;
        })
        .map((f) => f["main"]["temp"])
        .cast<num>()
        .toList();

    if (temps.isEmpty) return null;

    temps.sort();
    return temps.first.toDouble();
  }

  // Hourly Forecast
  List<dynamic> hourlyTimeline10() {
    if (_forecast.isEmpty) return [];

    final now = DateTime.now();

    final entries = _forecast.map((f) {
      final dt = DateTime.fromMillisecondsSinceEpoch(f["dt"] * 1000);
      return MapEntry(dt, f);
    }).toList();

    int closestIndex = 0;
    Duration? smallestDiff;

    for (int i = 0; i < entries.length; i++) {
      final diff = entries[i].key.difference(now).abs();
      if (smallestDiff == null || diff < smallestDiff) {
        smallestDiff = diff;
        closestIndex = i;
      }
    }

    List<dynamic> result = [];
    for (int i = 0; i < 10; i++) {
      final idx = closestIndex + i;
      if (idx < entries.length) result.add(entries[idx].value);
    }

    return result;
  }

  // Load forecast (5-days)
  Future<void> loadForecast() async {
    _forecastLoading = true;
    notifyListeners();

    try {
      final data = await _api.getForecast(_city);
      _rawForecast = data;
    } catch (_) {
      _rawForecast = [];
    } finally {
      _forecastLoading = false;
      notifyListeners();
    }
  }

  // Daily forecast summary
  List<Map<String, dynamic>> buildDailySummary(DateTime? selectedDate) {
    Map<String, List<dynamic>> grouped = {};

    for (var entry in _rawForecast) {
      final dt = DateTime.fromMillisecondsSinceEpoch(entry["dt"] * 1000);
      final dayKey = DateFormat('yyyy-MM-dd').format(dt);

      grouped.putIfAbsent(dayKey, () => []);
      grouped[dayKey]!.add(entry);
    }

    List<Map<String, dynamic>> result = [];

    grouped.forEach((day, entries) {
      final temps = entries.map((e) => e["main"]["temp"]).cast<num>().toList();
      temps.sort();

      final middayEntry = entries.firstWhere(
        (e) => DateTime.fromMillisecondsSinceEpoch(e["dt"] * 1000).hour == 12,
        orElse: () => entries[0],
      );

      result.add({
        "date": day,
        "min": temps.first.toDouble(),
        "max": temps.last.toDouble(),
        "icon": middayEntry["weather"][0]["icon"],
        "condition": middayEntry["weather"][0]["description"],
      });
    });

    result = result.take(5).toList();

    if (selectedDate != null) {
      final key = DateFormat('yyyy-MM-dd').format(selectedDate);
      result = result.where((d) => d["date"] == key).toList();
    }

    return result;
  }
}
