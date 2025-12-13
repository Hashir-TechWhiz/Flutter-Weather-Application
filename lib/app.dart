import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ViewModels
import 'package:weather_application/view_model/alert_view_model.dart';
import 'package:weather_application/view_model/weather_view_model.dart';
import 'package:weather_application/view_model/favorite_view_model.dart';

// Theme
import 'package:weather_application/core/theme/theme.dart';

// Initial Screen
import 'package:weather_application/view/splash/splash_view.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FavoriteViewModel()),
        ChangeNotifierProvider(create: (_) => WeatherViewModel()),
        ChangeNotifierProvider(create: (_) => AlertViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        darkTheme: darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
