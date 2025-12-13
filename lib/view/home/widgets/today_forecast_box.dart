import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/colors.dart';

class TodayForecastBox extends StatelessWidget {
  final List<dynamic> forecast;
  final List<dynamic> Function() hourlyTimeline10;

  const TodayForecastBox({
    super.key,
    required this.forecast,
    required this.hourlyTimeline10,
  });

  @override
  Widget build(BuildContext context) {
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 18,
                    color: AppColors.accentColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "TODAY'S FORECAST",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: secondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Text(
                "10H",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accentColor,
                  letterSpacing: 0.4,
                ),
              ),
            ],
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
}
