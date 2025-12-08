import 'package:flutter/material.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "Weather Alerts Coming Soon...",
        style: TextStyle(color: Theme.of(context).colorScheme.secondary),
      ),
    );
  }
}
