import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';

import 'info_title.dart';
import 'vertical_divider.dart';

class InfoBox extends StatelessWidget {
  final int? humidity;
  final double wind;
  final double? todayMax;
  final double? todayMin;

  const InfoBox({
    super.key,
    required this.humidity,
    required this.wind,
    required this.todayMax,
    required this.todayMin,
  });

  @override
  Widget build(BuildContext context) {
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
              InfoTile(
                icon: Icons.water_drop_rounded,
                value: "${humidity ?? '--'}",
                unit: "%",
                label: "Humidity",
                iconColor: const Color(0xFF4A90E2),
              ),
              const VerticalDividerWidget(),
              InfoTile(
                icon: Icons.air_rounded,
                value: (wind * 3.6).toStringAsFixed(1),
                unit: "km/h",
                label: "Wind Speed",
                iconColor: const Color(0xFF2ECC71),
              ),
              const VerticalDividerWidget(),
              InfoTile(
                icon: Icons.arrow_upward_rounded,
                value: todayMax?.toStringAsFixed(1) ?? '--',
                unit: "°C",
                label: "High",
                iconColor: const Color(0xFFE63946),
              ),
              const VerticalDividerWidget(),
              InfoTile(
                icon: Icons.arrow_downward_rounded,
                value: todayMin?.toStringAsFixed(1) ?? '--',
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
}
