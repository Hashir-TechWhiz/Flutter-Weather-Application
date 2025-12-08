import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_keys.dart';

class WeatherApiService {
  final String base = OPEN_WEATHER_BASE;
  final String apiKey = OPEN_WEATHER_API_KEY;

  /// -------------------------
  /// Current weather
  /// -------------------------
  Future<Map<String, dynamic>> getCurrentWeather(String city) async {
    final uri = Uri.parse(
      "$base/weather?q=${Uri.encodeComponent(city)}&appid=$apiKey&units=metric",
    );

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception("Failed current weather: ${res.body}");
    }
    return json.decode(res.body);
  }

  /// -------------------------
  /// 5 day / 3 hour forecast
  /// -------------------------
  Future<List<dynamic>> getForecast(String city) async {
    final uri = Uri.parse(
      "$base/forecast?q=${Uri.encodeComponent(city)}&appid=$apiKey&units=metric",
    );

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception("Failed forecast: ${res.body}");
    }

    final data = json.decode(res.body);
    return data["list"] ?? [];
  }

  /// -------------------------
  /// Geocoding
  /// -------------------------
  Future<List<dynamic>> searchCity(String query) async {
    final uri = Uri.parse(
      "https://api.openweathermap.org/geo/1.0/direct?q=${Uri.encodeComponent(query)}&limit=10&appid=$apiKey",
    );

    final res = await http.get(uri);
    if (res.statusCode != 200) return [];

    final List data = json.decode(res.body);

    // Keep ONLY Sri Lankan cities
    final List sriLankaOnly = data
        .where((item) => item["country"] == "LK")
        .toList();

    return sriLankaOnly;
  }
}
