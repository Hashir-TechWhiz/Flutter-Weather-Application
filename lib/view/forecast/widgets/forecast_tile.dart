import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class ForecastTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final String date;
  final bool isToday;

  const ForecastTile({
    super.key,
    required this.item,
    required this.date,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isToday
              ? AppColors.accentColor.withValues(alpha: 0.3)
              : AppColors.dividerColor,
          width: isToday ? 1.5 : 1,
        ),
        gradient: isToday
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.cardBackground,
                  AppColors.accentColor.withValues(alpha: 0.2),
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
          SizedBox(
            width: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday ? "TODAY" : date.split(',')[0].toUpperCase(),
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
              ),
            ),
          ),
          const Spacer(),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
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
                      color: AppColors.textSecondary,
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
  }
}
