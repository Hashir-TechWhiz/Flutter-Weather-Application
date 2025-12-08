import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_application/service/api_service.dart';

class ForecastPage extends StatefulWidget {
  const ForecastPage({super.key});

  @override
  State<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends State<ForecastPage> {
  final api = WeatherApiService();

  String city = "Kandy";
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
      final data = await api.getForecast(city);
      setState(() {
        rawForecast = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  // -------------------------------------------------------------
  // Convert 3-hour data → Daily min/max + representative icon
  // -------------------------------------------------------------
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

      // pick midday or first icon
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

  // -------------------------------------------------------------
  // UI
  // -------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final daily = buildDailySummary();

    // Modern dark mode colors
    const Color backgroundColor = Color(0xFF0A0E17);
    const Color cardBackground = Color(0xFF1A1F2E);
    const Color accentColor = Color(0xFF6C8DFA);
    const Color textPrimary = Color(0xFFE2E7F6);
    const Color textSecondary = Color(0xFF8A94B3);
    const Color dividerColor = Color(0xFF2A3145);
    const Color todayHighlight = Color(0xFF2A3A6E);
    const Color iconBackground = Color(0xFF23293B);

    return Scaffold(
      backgroundColor: backgroundColor,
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
                      color: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: dividerColor, width: 1),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: textPrimary,
                        size: 22,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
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
                            color: textSecondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: accentColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              city,
                              style: const TextStyle(
                                fontSize: 22,
                                color: textPrimary,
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
                              color: cardBackground,
                              shape: BoxShape.circle,
                              border: Border.all(color: dividerColor, width: 1),
                            ),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(
                                    accentColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "Loading forecast...",
                            style: TextStyle(
                              color: textSecondary,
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
                              color: cardBackground,
                              shape: BoxShape.circle,
                              border: Border.all(color: dividerColor, width: 1),
                            ),
                            child: const Icon(
                              Icons.cloud_off_outlined,
                              size: 40,
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "No forecast data",
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Check your connection and try again",
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _loadForecast,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: cardBackground,
                              foregroundColor: accentColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: accentColor),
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
                        color: dividerColor.withOpacity(0.5),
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
                            color: cardBackground,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isToday
                                  ? accentColor.withOpacity(0.3)
                                  : dividerColor,
                              width: isToday ? 1.5 : 1,
                            ),
                            gradient: isToday
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      cardBackground,
                                      todayHighlight.withOpacity(0.2),
                                    ],
                                  )
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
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
                                            ? accentColor
                                            : textSecondary,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      date.split(',')[1].trim(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: textPrimary,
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
                                  color: iconBackground,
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
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: textPrimary,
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
                                        color: accentColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${item["max"].toStringAsFixed(0)}°",
                                        style: const TextStyle(
                                          fontSize: 20,
                                          color: textPrimary,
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
                                        color: textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "${item["min"].toStringAsFixed(0)}°",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: textSecondary,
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
