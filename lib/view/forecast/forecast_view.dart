import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/colors.dart';
import '../../view_model/weather_view_model.dart';

import 'widgets/forecast_header.dart';
import 'widgets/forecast_loading.dart';
import 'widgets/forecast_empty.dart';
import 'widgets/forecast_list.dart';

class ForecastView extends StatefulWidget {
  final VoidCallback onBack;

  const ForecastView({super.key, required this.onBack});

  @override
  State<ForecastView> createState() => _ForecastViewState();
}

class _ForecastViewState extends State<ForecastView> {
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherViewModel>().loadForecast();
    });
  }

  Future<void> _selectDateFilter() async {
    DateTime now = DateTime.now();
    DateTime inFiveDays = now.add(const Duration(days: 5));

    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: inFiveDays,
      helpText: "Select a date (5-day forecast)",
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(primary: AppColors.accentColor),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherViewModel>();
    final daily = weather.buildDailySummary(selectedDate);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            ForecastHeader(
              city: weather.city,
              selectedDate: selectedDate,
              onBack: widget.onBack,
              onSelectDate: _selectDateFilter,
              onClearDate: () => setState(() => selectedDate = null),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: weather.forecastLoading
                  ? const ForecastLoading()
                  : daily.isEmpty
                  ? ForecastEmpty(onRetry: weather.loadForecast)
                  : ForecastList(daily: daily),
            ),
          ],
        ),
      ),
    );
  }
}
