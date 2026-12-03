import 'package:flutter/material.dart';
import 'package:skycast/core/theme/weather_visuals.dart';
import 'package:skycast/core/utils/date_formatters.dart';
import 'package:skycast/core/utils/unit_converter.dart';
import 'package:skycast/core/widgets/glass_card.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/weather/domain/entities/air_quality.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';

class DetailsGrid extends StatelessWidget {
  const DetailsGrid({
    super.key,
    required this.forecast,
    required this.settings,
    this.airQuality,
  });

  final WeatherForecast forecast;
  final AppSettings settings;
  final AirQuality? airQuality;

  String _uvLabel(double uv) {
    if (uv < 3) return 'Low';
    if (uv < 6) return 'Moderate';
    if (uv < 8) return 'High';
    if (uv < 11) return 'Very high';
    return 'Extreme';
  }

  @override
  Widget build(BuildContext context) {
    final c = forecast.current;
    final today = forecast.today;
    final visibility = forecast.currentVisibility;
    final aqi = airQuality;

    final tiles = <_Detail>[
      _Detail(Icons.water_drop_outlined, 'Humidity', '${c.humidity}%'),
      _Detail(
        Icons.air_rounded,
        'Wind',
        '${UnitConverter.windSpeed(c.windSpeed, settings.windUnit)} '
            '${UnitConverter.compassDirection(c.windDirection)}',
      ),
      if (today != null)
        _Detail(
          Icons.wb_sunny_outlined,
          'UV index',
          '${today.uvIndexMax.round()} · ${_uvLabel(today.uvIndexMax)}',
        ),
      if (aqi != null)
        _Detail(
          Icons.masks_outlined,
          'Air quality',
          '${aqi.usAqi} · ${aqi.level.label}',
          accent: WeatherVisuals.aqiColor(aqi.usAqi),
        ),
      if (today != null) ...[
        _Detail(
          Icons.wb_twilight_rounded,
          'Sunrise',
          DateFormatters.time(today.sunrise),
        ),
        _Detail(
          Icons.nights_stay_outlined,
          'Sunset',
          DateFormatters.time(today.sunset),
        ),
      ],
      _Detail(Icons.speed_rounded, 'Pressure', '${c.pressure.round()} hPa'),
      if (visibility != null)
        _Detail(
          Icons.visibility_outlined,
          'Visibility',
          UnitConverter.visibility(visibility),
        ),
    ];

    return GlassCard(
      title: 'Details',
      icon: Icons.info_outline_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 2 columns on phones, 4 on wide cards.
          final columns = constraints.maxWidth > 520 ? 4 : 2;
          const spacing = 12.0;
          final tileWidth =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final t in tiles)
                SizedBox(width: tileWidth, child: _DetailTile(detail: t)),
            ],
          );
        },
      ),
    );
  }
}

class _Detail {
  const _Detail(this.icon, this.label, this.value, {this.accent});

  final IconData icon;
  final String label;
  final String value;
  final Color? accent;
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.detail});

  final _Detail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(detail.icon, size: 16, color: Colors.white70),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  detail.label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              if (detail.accent != null)
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: detail.accent,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            detail.value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
