import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/colors.dart';
import '../../data/models/favorite_city.dart';
import '../../view_model/favorite_view_model.dart';
import '../../view_model/weather_view_model.dart';

import 'widgets/search_bar.dart';
import 'widgets/info_box.dart';
import 'widgets/today_forecast_box.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final weather = context.read<WeatherViewModel>();

      if (weather.current.isEmpty) {
        weather.fetchWeather(weather.city);
      }
    });
  }

  String iconUrl(String icon) =>
      "https://openweathermap.org/img/wn/$icon@4x.png";

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherViewModel>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final error = weather.error;
      if (error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: Colors.deepPurple,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
      }
    });

    final current = weather.current;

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
              child: SearchBarWidget(
                onSubmitted: (v) {
                  if (v.trim().isEmpty) return;
                  weather.fetchWeather(v.trim());
                },
              ),
            ),
          ),

          // Favorite button
          GestureDetector(
            onTap: () async {
              final fav = context.read<FavoriteViewModel>();

              if (fav.isFavorite(weather.city)) {
                final item = fav.cities.firstWhere(
                  (c) => c.name.toLowerCase() == weather.city.toLowerCase(),
                );
                await fav.removeCity(item.id!);
              } else {
                await fav.addCity(
                  FavoriteCity(
                    name: weather.city,
                    country: weather.country,
                    temperature: temp ?? 0,
                    weatherIcon: icon,
                  ),
                );
              }
            },
            child: Container(
              margin: const EdgeInsets.only(right: 16, left: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                shape: BoxShape.circle,
              ),
              child: Consumer<FavoriteViewModel>(
                builder: (_, fav, __) {
                  final isFav = fav.isFavorite(weather.city);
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
      body: weather.isLoading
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
          : _buildContent(context, weather, temp, desc, icon, humidity, wind),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WeatherViewModel weather,
    double? temp,
    String desc,
    String icon,
    int? humidity,
    double wind,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Text(
            "${weather.city}, ${weather.country}",
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "${temp?.toStringAsFixed(1)}°",
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: AppColors.iconBackground.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.network(iconUrl(icon), width: 120, height: 120),
            ),
          ),
          const SizedBox(height: 32),
          InfoBox(
            humidity: humidity,
            wind: wind,
            todayMax: weather.todayMax(),
            todayMin: weather.todayMin(),
          ),
          const SizedBox(height: 32),
          TodayForecastBox(
            forecast: weather.forecast,
            hourlyTimeline10: weather.hourlyTimeline10,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
