import 'package:flutter/material.dart';

import '../data/datasources/alert_local.dart';
import '../data/models/weather_alert.dart';

class AlertViewModel extends ChangeNotifier {
  List<WeatherAlert> alerts = [];

  AlertViewModel() {
    loadAlerts();
  }

  Future<void> loadAlerts() async {
    alerts = await AlertLocal.instance.getAlerts();
    notifyListeners();
  }

  Future<void> addAlert(WeatherAlert alert) async {
    await AlertLocal.instance.addAlert(alert);
    await loadAlerts();
  }

  Future<void> removeAlert(int id) async {
    await AlertLocal.instance.deleteAlert(id);
    await loadAlerts();
  }
}
