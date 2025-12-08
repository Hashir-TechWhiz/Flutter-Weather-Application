import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:weather_application/core/constants/colors.dart';
import 'package:weather_application/models/favorite_city.dart';
import 'package:weather_application/provider/favorite_provider.dart';
import 'package:weather_application/provider/weather_provider.dart';
import 'package:weather_application/service/api_service.dart';

class WeatherAppHomeScreen extends StatefulWidget {
  const WeatherAppHomeScreen({super.key});

  @override
  State<WeatherAppHomeScreen> createState() => _WeatherAppHomeScreenState();
}

class _WeatherAppHomeScreenState extends State<WeatherAppHomeScreen> {
  final WeatherApiService api = WeatherApiService();

  String city = "Kandy";
  String country = "Sri Lanka";

  Map<String, dynamic> current = {};
  List<dynamic> forecast = [];

  bool loading = false;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadWeather(city);
  }

  // ---------------------------------------------------------------------------
  // LOAD WEATHER
  // ---------------------------------------------------------------------------
  Future<void> _loadWeather(String query) async {
    setState(() => loading = true);

    try {
      final geo = await api.searchCity(query);
      if (geo.isEmpty) return _error("City not found.");

      city = geo[0]["name"];
      country = "Sri Lanka";

      final cw = await api.getCurrentWeather(query);
      final fc = await api.getForecast(query);

      if (!mounted) return;

      Provider.of<WeatherProvider>(
        context,
        listen: false,
      ).updateWeather(city, fc);

      setState(() {
        city = query;
        current = cw;
        forecast = fc;
        loading = false;
      });

      setState(() {
        city = query;
        current = cw;
        forecast = fc;
        loading = false;
      });
    } catch (e) {
      _error("Failed to fetch weather.");
    }
  }

  void _error(String msg) {
    if (!mounted) return;
    setState(() => loading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------------------------------------------------------------------
  // ICON URL
  // ---------------------------------------------------------------------------
  String iconUrl(String icon) =>
      "https://openweathermap.org/img/wn/$icon@4x.png";

  // ---------------------------------------------------------------------------
  // TODAY MAX TEMP
  // ---------------------------------------------------------------------------
  double? todayMax() {
    if (forecast.isEmpty) return null;

    final now = DateTime.now();

    final temps = forecast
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

  // ---------------------------------------------------------------------------
  // TODAY MIN TEMP
  // ---------------------------------------------------------------------------
  double? todayMin() {
    if (forecast.isEmpty) return null;

    final now = DateTime.now();

    final temps = forecast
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

  // ---------------------------------------------------------------------------
  // UPCOMING HOURLY FORECAST (10 upcoming slots)
  // ---------------------------------------------------------------------------
  List<dynamic> hourlyTimeline10() {
    if (forecast.isEmpty) return [];

    final now = DateTime.now();

    // Convert forecast into list of (dt, entry)
    final List<MapEntry<DateTime, dynamic>> entries = forecast.map((f) {
      final dt = DateTime.fromMillisecondsSinceEpoch(f["dt"] * 1000);
      return MapEntry(dt, f);
    }).toList();

    // Find closest index to now
    int closestIndex = 0;
    Duration? smallestDiff;
    for (int i = 0; i < entries.length; i++) {
      final diff = entries[i].key.difference(now).abs();
      if (smallestDiff == null || diff < smallestDiff) {
        smallestDiff = diff;
        closestIndex = i;
      }
    }

    // collect 10 future slots including the closest one
    List<dynamic> result = [];
    for (int i = 0; i < 10; i++) {
      final idx = closestIndex + i;
      if (idx < entries.length) result.add(entries[idx].value);
    }

    return result;
  }

  // ---------------------------------------------------------------------------
  // TODAY FORECAST UI
  // ---------------------------------------------------------------------------
  Widget _todayForecastBox(BuildContext context) {
    final slots = hourlyTimeline10();
    final secondary = AppColors.textPrimary;

    if (slots.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.dividerColor.withValues(alpha: 0.3),
          ),
        ),
        child: Center(
          child: Text(
            "Hourly forecast unavailable",
            style: TextStyle(
              color: secondary.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    // Find highlighted (closest to now) index
    final now = DateTime.now();
    int highlightedIndex = 0;
    Duration? bestDiff;

    for (int i = 0; i < slots.length; i++) {
      final dt = DateTime.fromMillisecondsSinceEpoch(slots[i]["dt"] * 1000);
      final diff = dt.difference(now).abs();
      if (bestDiff == null || diff < bestDiff) {
        bestDiff = diff;
        highlightedIndex = i;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            "TODAY'S FORECAST",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: secondary,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 16),

        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: slots.length,
            itemBuilder: (context, index) {
              final item = slots[index];
              final dt = DateTime.fromMillisecondsSinceEpoch(item["dt"] * 1000);
              final time = DateFormat('ha').format(dt).toLowerCase();
              final tempLabel = "${item["main"]["temp"]?.toStringAsFixed(1)}°";
              final iconCode = item["weather"]?[0]?["icon"] ?? "";
              final isNow = index == highlightedIndex;

              return Container(
                width: 76,
                margin: EdgeInsets.only(
                  left: index == 0 ? 4 : 8,
                  right: index == slots.length - 1 ? 4 : 8,
                ),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isNow
                        ? AppColors.accentColor
                        : AppColors.dividerColor.withValues(alpha: 0.2),
                    width: isNow ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        isNow ? "Now" : time,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isNow
                              ? AppColors.accentColor
                              : secondary.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.iconBackground.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Image.network(
                          "https://openweathermap.org/img/wn/$iconCode@2x.png",
                          width: 36,
                          height: 36,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tempLabel,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: secondary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final temp = current["main"]?["temp"]?.toDouble();
    final desc = current["weather"]?[0]["description"] ?? "";
    final icon = current["weather"]?[0]["icon"] ?? "";
    final humidity = current["main"]?["humidity"];
    final wind = current["wind"]?["speed"]?.toDouble() ?? 0.0;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        actions: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(left: 20, right: 8),
              child: _searchBar(context),
            ),
          ),

          // FAVORITE BUTTON
          GestureDetector(
            onTap: () async {
              final fav = Provider.of<FavoriteProvider>(context, listen: false);

              // If already favorite → remove
              if (fav.isFavorite(city)) {
                final item = fav.cities.firstWhere(
                  (c) => c.name.toLowerCase() == city.toLowerCase(),
                );
                await fav.removeCity(item.id!);
              }
              // If not favorite → add
              else {
                await fav.addCity(
                  FavoriteCity(
                    name: city,
                    country: country,
                    temperature: current["main"]["temp"]?.toDouble() ?? 0,
                    weatherIcon: current["weather"][0]["icon"] ?? "01d",
                  ),
                );
              }

              setState(() {});
            },

            child: Container(
              margin: const EdgeInsets.only(right: 16, left: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                shape: BoxShape.circle,
              ),

              child: Consumer<FavoriteProvider>(
                builder: (_, fav, __) {
                  final isFav = fav.isFavorite(city);

                  return Icon(
                    isFav ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 26,
                    color: isFav
                        ? AppColors.accentColor
                        : AppColors.textSecondary,
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: loading
          ? Center(
              child: CircularProgressIndicator(color: AppColors.accentColor),
            )
          : current.isEmpty
          ? Center(
              child: Text(
                "No data",
                style: TextStyle(color: AppColors.textPrimary),
              ),
            )
          : _buildContent(context, temp, desc, icon, humidity, wind),
    );
  }

  // SEARCH BAR - Updated with AppColors
  Widget _searchBar(BuildContext context) {
    return Container(
      width: 280,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.dividerColor.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
        cursorColor: AppColors.accentColor,
        cursorHeight: 18,
        cursorWidth: 1.5,
        onSubmitted: (v) {
          if (v.trim().isEmpty) return _error("Enter a city name.");
          _loadWeather(v.trim());
        },
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 12),
            child: Icon(
              Icons.search_rounded,
              color: AppColors.textSecondary.withValues(alpha: 0.7),
              size: 22,
            ),
          ),
          hintText: "Search for city...",
          hintStyle: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.5),
            fontSize: 15,
            fontWeight: FontWeight.w400,
          ),
          contentPadding: const EdgeInsets.only(top: 14, bottom: 14),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
        ),
      ),
    );
  }

  // MAIN BODY UI - Updated with AppColors
  // MAIN BODY UI - Enhanced Clean Design
  Widget _buildContent(
    BuildContext context,
    double? temp,
    String desc,
    String icon,
    int? humidity,
    double wind,
  ) {
    final secondary = AppColors.textPrimary;
    final primaryText = AppColors.textSecondary;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 24),

          // Location
          Text(
            "$city, $country",
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: secondary,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          // Temperature
          Text(
            "${temp?.toStringAsFixed(1)}°",
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w800,
              color: secondary,
              height: 0.9,
            ),
          ),

          const SizedBox(height: 12),

          // Description
          Text(
            desc.replaceFirst(desc[0], desc[0].toUpperCase()),
            style: TextStyle(
              fontSize: 20,
              color: primaryText,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 24),

          // Weather Icon
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: AppColors.iconBackground,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: Image.network(
                iconUrl(icon),
                width: 120,
                height: 120,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Divider
          Container(
            width: 120,
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dividerColor.withValues(alpha: 0),
                  AppColors.dividerColor.withValues(alpha: 0.3),
                  AppColors.dividerColor.withValues(alpha: 0),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Info Box
          _infoBox(context, humidity, wind),

          const SizedBox(height: 32),

          // Divider
          Container(
            width: 120,
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dividerColor.withValues(alpha: 0),
                  AppColors.dividerColor.withValues(alpha: 0.3),
                  AppColors.dividerColor.withValues(alpha: 0),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Today's Forecast
          _todayForecastBox(context),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // INFO BOX - Updated with AppColors
  Widget _infoBox(BuildContext context, int? humidity, double wind) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.dividerColor.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.cardBackground,
            AppColors.cardBackground.withValues(alpha: 0.95),
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoTile(
                context,
                icon: Icons.water_drop_rounded,
                value: "${humidity ?? '--'}",
                unit: "%",
                label: "Humidity",
                iconColor: const Color(0xFF4A90E2),
              ),
              _verticalDivider(),
              _infoTile(
                context,
                icon: Icons.air_rounded,
                value: (wind * 3.6).toStringAsFixed(1),
                unit: "km/h",
                label: "Wind Speed",
                iconColor: const Color(0xFF2ECC71),
              ),
              _verticalDivider(),
              _infoTile(
                context,
                icon: Icons.arrow_upward_rounded,
                value: todayMax()?.toStringAsFixed(1) ?? '--',
                unit: "°C",
                label: "High",
                iconColor: const Color(0xFFE63946),
              ),
              _verticalDivider(),
              _infoTile(
                context,
                icon: Icons.arrow_downward_rounded,
                value: todayMin()?.toStringAsFixed(1) ?? '--',
                unit: "°C",
                label: "Low",
                iconColor: const Color(0xFF457B9D),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.dividerColor.withValues(alpha: 0.1),
                  AppColors.dividerColor,
                  AppColors.dividerColor.withValues(alpha: 0.1),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppColors.textSecondary.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 6),
              Text(
                "Real-time weather metrics",
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.dividerColor.withValues(alpha: 0.2),
      ),
    );
  }

  Widget _infoTile(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String unit,
    required String label,
    required Color iconColor,
  }) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minWidth: 70),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.iconBackground,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.dividerColor.withValues(alpha: 0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(child: Icon(icon, size: 24, color: iconColor)),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
