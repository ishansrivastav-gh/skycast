import 'package:flutter/material.dart';
import 'package:skycast/core/theme/weather_visuals.dart';
import 'package:skycast/core/utils/date_formatters.dart';
import 'package:skycast/core/utils/unit_converter.dart';
import 'package:skycast/core/widgets/glass_card.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';

/// 7-day list with a min/max range bar scaled across the whole week.
class DailyForecastList extends StatelessWidget {
  const DailyForecastList({
    super.key,
    required this.days,
    required this.today,
    required this.unit,
  });

  final List<DailyForecast> days;
  final DateTime today;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    final weekMin =
        days.map((d) => d.minTemperature).reduce((a, b) => a < b ? a : b);
    final weekMax =
        days.map((d) => d.maxTemperature).reduce((a, b) => a > b ? a : b);
    final span = (weekMax - weekMin).abs() < 0.1 ? 1.0 : weekMax - weekMin;

    return GlassCard(
      title: '7-day forecast',
      icon: Icons.calendar_month_rounded,
      child: Column(
        children: [
          for (final d in days)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 82,
                    child: Text(
                      DateFormatters.dayLabel(d.date, today),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    WeatherVisuals.icon(d.condition),
                    color: WeatherVisuals.iconColor(d.condition),
                    size: 22,
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      d.precipitationProbability >= 10
                          ? '${d.precipitationProbability}%'
                          : '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFBAE6FD),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(
                      UnitConverter.temperature(d.minTemperature, unit),
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _RangeBar(
                      start: (d.minTemperature - weekMin) / span,
                      end: (d.maxTemperature - weekMin) / span,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 36,
                    child: Text(
                      UnitConverter.temperature(d.maxTemperature, unit),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.start, required this.end});

  /// 0..1 fractions of the week's temperature range.
  final double start;
  final double end;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final left = (start.clamp(0.0, 1.0)) * w;
        final width = ((end - start).clamp(0.05, 1.0)) * w;
        return SizedBox(
          height: 6,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Positioned(
                left: left,
                width: width.clamp(0.0, w - left),
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7DD3FC), Color(0xFFFBBF24)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
