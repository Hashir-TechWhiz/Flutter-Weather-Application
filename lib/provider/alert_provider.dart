import 'package:flutter/material.dart';
import '../models/weather_alert.dart';
import 'package:weather_application/database/alert_db.dart';

class AlertProvider extends ChangeNotifier {
  List<WeatherAlert> alerts = [];

  AlertProvider() {
    loadAlerts();
  }

  Future<void> loadAlerts() async {
    alerts = await AlertDatabase.instance.getAlerts();
    notifyListeners();
  }

  Future<void> addAlert(WeatherAlert alert) async {
    await AlertDatabase.instance.addAlert(alert);
    await loadAlerts();
  }

  Future<void> removeAlert(int id) async {
    await AlertDatabase.instance.deleteAlert(id);
    await loadAlerts();
  }
}
