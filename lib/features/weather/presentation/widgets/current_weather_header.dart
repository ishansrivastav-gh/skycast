import 'package:flutter/material.dart';
import 'package:skycast/core/theme/weather_visuals.dart';
import 'package:skycast/core/utils/unit_converter.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';
import 'package:skycast/features/weather/domain/usecases/get_rain_alert.dart';

class CurrentWeatherHeader extends StatelessWidget {
  const CurrentWeatherHeader({
    super.key,
    required this.city,
    required this.forecast,
    required this.unit,
    this.rainAlert,
  });

  final City city;
  final WeatherForecast forecast;
  final TemperatureUnit unit;
  final RainAlert? rainAlert;

  @override
  Widget build(BuildContext context) {
    final current = forecast.current;
    final today = forecast.today;
    final textTheme = Theme.of(context).textTheme;
    final subtitle = city.isCurrentLocation
        ? forecast.timezone.replaceAll('_', ' ')
        : city.subtitle;

    return Semantics(
      label:
          '${city.name}, ${UnitConverter.temperature(current.temperature, unit)}, '
          '${current.description}',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (city.isCurrentLocation) ...[
                const Icon(Icons.near_me_rounded,
                    color: Colors.white, size: 20),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  city.name,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                WeatherVisuals.icon(current.condition, isDay: current.isDay),
                size: 64,
                color: WeatherVisuals.iconColor(
                  current.condition,
                  isDay: current.isDay,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                UnitConverter.temperature(current.temperature, unit),
                style: textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w300,
                  fontSize: 88,
                ),
              ),
            ],
          ),
          Text(
            current.description,
            style: textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            [
              if (today != null)
                'H ${UnitConverter.temperature(today.maxTemperature, unit)}  '
                    'L ${UnitConverter.temperature(today.minTemperature, unit)}',
              'Feels like '
                  '${UnitConverter.temperature(current.apparentTemperature, unit)}',
            ].join('  ·  '),
            style: textTheme.bodyLarge?.copyWith(color: Colors.white70),
          ),
          if (rainAlert != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0EA5E9).withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white38),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.umbrella_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      rainAlert!.message,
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
        ],
      ),
    );
  }
}
