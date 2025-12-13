import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/colors.dart';
import 'forecast_tile.dart';

class ForecastList extends StatelessWidget {
  final List<Map<String, dynamic>> daily;

  const ForecastList({super.key, required this.daily});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      itemCount: daily.length,
      separatorBuilder: (_, i) => Divider(
        color: AppColors.dividerColor.withValues(alpha: 0.5),
        height: 1,
        indent: 20,
        endIndent: 20,
      ),
      itemBuilder: (_, i) {
        final item = daily[i];

        final date = DateFormat(
          'EEE, MMM d',
        ).format(DateTime.parse(item["date"]));

        final today = DateFormat('EEE, MMM d').format(DateTime.now());
        final isToday = date == today;

        return ForecastTile(item: item, date: date, isToday: isToday);
      },
    );
  }
}
