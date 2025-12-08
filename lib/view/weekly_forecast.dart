import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeeklyForecast extends StatelessWidget {
  final String city;
  final List<dynamic> daily;

  const WeeklyForecast({super.key, required this.city, required this.daily});

  /// Format UNIX date (dt)
  String formatDate(int unix) {
    final dt = DateTime.fromMillisecondsSinceEpoch(unix * 1000);
    return DateFormat('EEE, d MMM').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        title: Text(
          "$city - Weekly Forecast",
          style: TextStyle(color: Theme.of(context).colorScheme.secondary),
        ),
      ),

      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: daily.isEmpty
              ? Center(
                  child: Text(
                    "No forecast data available",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),

                    Expanded(
                      child: ListView.builder(
                        itemCount: daily.length,
                        itemBuilder: (context, index) {
                          final day = daily[index];

                          final date = formatDate(day["dt"]);
                          final description = day["weather"][0]["description"];
                          final iconCode = day["weather"][0]["icon"];
                          final iconUrl =
                              "https://openweathermap.org/img/wn/${iconCode}@2x.png";

                          final maxTemp = day["temp"]["max"]?.toDouble() ?? 0.0;
                          final minTemp = day["temp"]["min"]?.toDouble() ?? 0.0;
                          final humidity = day["humidity"] ?? "--";
                          final wind = ((day["wind_speed"] ?? 0) * 3.6)
                              .toStringAsFixed(1); // m/s → km/h

                          return Card(
                            color: Colors.black26,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: ListTile(
                              leading: Image.network(iconUrl, width: 50),
                              title: Text(
                                date,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                "$description\nMax: ${maxTemp.toStringAsFixed(1)}°C   Min: ${minTemp.toStringAsFixed(1)}°C",
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.secondary,
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "Humidity: $humidity%",
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.secondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    "Wind: $wind km/h",
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.secondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
