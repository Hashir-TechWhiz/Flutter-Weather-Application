import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_application/service/api_service.dart';
import 'package:weather_application/core/constants/colors.dart';
import 'package:provider/provider.dart';
import 'package:weather_application/provider/weather_provider.dart';

class ForecastPage extends StatefulWidget {
  final VoidCallback onBack;

  const ForecastPage({super.key, required this.onBack});

  @override
  State<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends State<ForecastPage> {
  final api = WeatherApiService();

  String city = "";
  List<dynamic> rawForecast = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _loadForecast();
  }

  Future<void> _loadForecast() async {
    setState(() => loading = true);

    try {
      // read current selected city from provider
      final provider = Provider.of<WeatherProvider>(context, listen: false);
      final newCity = provider.city;

      // load forecast for selected city
      final data = await api.getForecast(newCity);

      setState(() {
        city = newCity;
        rawForecast = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  List<Map<String, dynamic>> buildDailySummary() {
    Map<String, List<dynamic>> grouped = {};

    for (var entry in rawForecast) {
      final dt = DateTime.fromMillisecondsSinceEpoch(entry["dt"] * 1000);
      final dayKey = DateFormat('yyyy-MM-dd').format(dt);

      grouped.putIfAbsent(dayKey, () => []);
      grouped[dayKey]!.add(entry);
    }

    List<Map<String, dynamic>> result = [];

    grouped.forEach((day, entries) {
      // temps
      final temps = entries.map((e) => e["main"]["temp"]).cast<num>().toList();
      temps.sort();
      final min = temps.first.toDouble();
      final max = temps.last.toDouble();

      final middayEntry = entries.firstWhere((e) {
        final hour = DateTime.fromMillisecondsSinceEpoch(e["dt"] * 1000).hour;
        return hour == 12;
      }, orElse: () => entries[0]);

      final icon = middayEntry["weather"][0]["icon"];
      final condition = middayEntry["weather"][0]["description"];

      result.add({
        "date": day,
        "min": min,
        "max": max,
        "icon": icon,
        "condition": condition,
      });
    });

    // Only show next 5 days
    return result.take(5).toList();
  }

  // UI
  @override
  Widget build(BuildContext context) {
    final daily = buildDailySummary();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.dividerColor,
                        width: 1,
                      ),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.textPrimary,
                        size: 22,
                      ),
                      onPressed: widget.onBack,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "5-DAY FORECAST",
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: AppColors.accentColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              city,
                              style: TextStyle(
                                fontSize: 22,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Main content
            Expanded(
              child: loading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.dividerColor,
                                width: 1,
                              ), // Updated
                            ),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(
                                    AppColors.accentColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "Loading forecast...",
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : daily.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.dividerColor,
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.cloud_off_outlined,
                              size: 40,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "No forecast data",
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Check your connection and try again",
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _loadForecast,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.cardBackground,
                              foregroundColor: AppColors.accentColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: AppColors.accentColor),
                              ),
                            ),
                            child: const Text(
                              "TRY AGAIN",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                      itemCount: daily.length,
                      separatorBuilder: (_, i) => Divider(
                        color: AppColors.dividerColor.withValues(alpha: 0.5),
                        height: 1,
                        indent: 20,
                        endIndent: 20,
                      ),
                      itemBuilder: (_, i) {
                        final item = daily[i];
                        final date = DateFormat(
                          'EEE, MMM d',
                        ).format(DateTime.parse(item["date"]));
                        final today = DateFormat(
                          'EEE, MMM d',
                        ).format(DateTime.now());
                        final isToday = date == today;

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isToday
                                  ? AppColors.accentColor.withValues(
                                      alpha: 0.3,
                                    ) // Updated
                                  : AppColors.dividerColor,
                              width: isToday ? 1.5 : 1,
                            ),
                            gradient: isToday
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.cardBackground,
                                      AppColors.accentColor.withValues(
                                        alpha: 0.2,
                                      ),
                                    ],
                                  )
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Date Column
                              SizedBox(
                                width: 80,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isToday
                                          ? "TODAY"
                                          : date.split(',')[0].toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isToday
                                            ? AppColors.accentColor
                                            : AppColors.textSecondary,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      date.split(',')[1].trim(),
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Spacer(),

                              // Weather Icon
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.iconBackground,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Image.network(
                                    "https://openweathermap.org/img/wn/${item["icon"]}@2x.png",
                                    width: 40,
                                    height: 40,
                                    color: Colors.white,
                                  ),
                                ),
                              ),

                              const Spacer(),

                              // Condition
                              SizedBox(
                                width: 100,
                                child: Text(
                                  item["condition"].toString().replaceFirst(
                                    item["condition"][0],
                                    item["condition"][0].toUpperCase(),
                                  ),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),

                              const Spacer(),

                              // Temperatures
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.arrow_upward_rounded,
                                        size: 16,
                                        color: AppColors.accentColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${item["max"].toStringAsFixed(0)}°",
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.arrow_downward_rounded,
                                        size: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${item["min"].toStringAsFixed(0)}°",
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: AppColors
                                              .textSecondary, // Updated
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
