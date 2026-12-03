import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:skycast/core/utils/date_formatters.dart';
import 'package:skycast/core/utils/unit_converter.dart';
import 'package:skycast/core/widgets/glass_card.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';

/// Line chart of temperature for the next 24 hours.
class TemperatureChart extends StatelessWidget {
  const TemperatureChart({super.key, required this.hours, required this.unit});

  final List<HourlyForecast> hours;
  final TemperatureUnit unit;

  double _value(double celsius) => unit == TemperatureUnit.celsius
      ? celsius
      : UnitConverter.celsiusToFahrenheit(celsius);

  @override
  Widget build(BuildContext context) {
    if (hours.length < 2) return const SizedBox.shrink();

    final spots = [
      for (var i = 0; i < hours.length; i++)
        FlSpot(i.toDouble(), _value(hours[i].temperature)),
    ];
    final ys = spots.map((s) => s.y);
    final minY = ys.reduce((a, b) => a < b ? a : b) - 2;
    final maxY = ys.reduce((a, b) => a > b ? a : b) + 2;

    return GlassCard(
      title: 'Temperature trend',
      icon: Icons.show_chart_rounded,
      child: SizedBox(
        height: 150,
        child: LineChart(
          LineChartData(
            minY: minY,
            maxY: maxY,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            lineTouchData: const LineTouchData(enabled: false),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  interval: ((maxY - minY) / 3).clamp(1, 100).toDouble(),
                  getTitlesWidget: (value, meta) => Text(
                    '${value.round()}°',
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  interval: 6,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= hours.length || value != i.toDouble()) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        DateFormatters.hour(hours[i].time),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                preventCurveOverShooting: true,
                color: Colors.white,
                barWidth: 3,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.35),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
