import 'package:flutter/material.dart';
import 'package:skycast/core/theme/weather_visuals.dart';
import 'package:skycast/core/utils/date_formatters.dart';
import 'package:skycast/core/utils/unit_converter.dart';
import 'package:skycast/core/widgets/glass_card.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';

class HourlyForecastStrip extends StatelessWidget {
  const HourlyForecastStrip({
    super.key,
    required this.hours,
    required this.unit,
  });

  final List<HourlyForecast> hours;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      title: 'Next 24 hours',
      icon: Icons.schedule_rounded,
      padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
      child: SizedBox(
        height: 116,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(right: 16),
          itemCount: hours.length,
          separatorBuilder: (_, __) => const SizedBox(width: 18),
          itemBuilder: (context, i) {
            final h = hours[i];
            return Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  i == 0 ? 'Now' : DateFormatters.hour(h.time),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                Icon(
                  WeatherVisuals.icon(h.condition, isDay: h.isDay),
                  color: WeatherVisuals.iconColor(h.condition, isDay: h.isDay),
                  size: 26,
                ),
                Text(
                  h.precipitationProbability > 0
                      ? '${h.precipitationProbability}%'
                      : '',
                  style: const TextStyle(
                    color: Color(0xFFBAE6FD),
                    fontSize: 12,
                  ),
                ),
                Text(
                  UnitConverter.temperature(h.temperature, unit),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
