import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/colors.dart';
import '../../view_model/alert_view_model.dart';

import 'widgets/alert_card.dart';
import 'widgets/alert_dialog.dart';
import 'widgets/alert_empty_state.dart';

class AlertsView extends StatelessWidget {
  const AlertsView({super.key});

  @override
  Widget build(BuildContext context) {
    final alertProvider = Provider.of<AlertViewModel>(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "WEATHER ALERTS",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accentColor,
        onPressed: () {
          showDialog(context: context, builder: (_) => const AddAlertDialog());
        },
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: alertProvider.alerts.isEmpty
          ? const AlertsEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              itemCount: alertProvider.alerts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final alert = alertProvider.alerts[index];
                return AlertCard(
                  alert: alert,
                  mapIcon: _mapIcon,
                  getSeverityColor: _getSeverityColor,
                  onDismissed: () {
                    alertProvider.removeAlert(alert.id!);
                  },
                );
              },
            ),
    );
  }

  // helper methods
  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case "high":
        return const Color(0xFFE63946);
      case "medium":
        return const Color(0xFFF4A261);
      case "low":
        return AppColors.accentColor;
      default:
        return AppColors.accentColor;
    }
  }

  IconData _mapIcon(String icon) {
    switch (icon) {
      case "rain":
        return Icons.water_drop_rounded;
      case "temp":
        return Icons.thermostat_rounded;
      case "wind":
        return Icons.air_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }
}
