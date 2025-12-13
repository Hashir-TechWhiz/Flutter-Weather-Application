import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class ForecastHeader extends StatelessWidget {
  final String city;
  final DateTime? selectedDate;
  final VoidCallback onBack;
  final VoidCallback onSelectDate;
  final VoidCallback onClearDate;

  const ForecastHeader({
    super.key,
    required this.city,
    required this.selectedDate,
    required this.onBack,
    required this.onSelectDate,
    required this.onClearDate,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.dividerColor),
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
              ),
              onPressed: onBack,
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
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.dividerColor),
            ),
            child: IconButton(
              icon: Icon(
                selectedDate == null
                    ? Icons.calendar_month_rounded
                    : Icons.close_rounded,
                color: AppColors.accentColor,
              ),
              onPressed: selectedDate == null ? onSelectDate : onClearDate,
            ),
          ),
        ],
      ),
    );
  }
}
