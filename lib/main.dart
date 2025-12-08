import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:weather_application/provider/alert_provider.dart';
import 'package:weather_application/provider/weather_provider.dart';
import 'package:weather_application/provider/favorite_provider.dart';

import 'package:weather_application/theme/theme.dart';
import 'package:weather_application/view/splash_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoriteProvider()..loadCities()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => AlertProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      darkTheme: darkTheme,
      home: const SplashScreen(),
    );
  }
}
