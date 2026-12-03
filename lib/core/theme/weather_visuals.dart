import 'package:flutter/material.dart';
import 'package:skycast/features/weather/domain/entities/weather_condition.dart';

/// Icons and background gradients for each condition (presentation only,
/// so the domain enum stays free of Flutter imports).
class WeatherVisuals {
  WeatherVisuals._();

  static IconData icon(WeatherCondition c, {bool isDay = true}) {
    switch (c) {
      case WeatherCondition.clear:
        return isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round;
      case WeatherCondition.partlyCloudy:
        return isDay ? Icons.wb_cloudy_outlined : Icons.nights_stay_outlined;
      case WeatherCondition.cloudy:
        return Icons.cloud_rounded;
      case WeatherCondition.fog:
        return Icons.foggy;
      case WeatherCondition.drizzle:
        return Icons.grain_rounded;
      case WeatherCondition.rain:
        return Icons.water_drop_rounded;
      case WeatherCondition.snow:
        return Icons.ac_unit_rounded;
      case WeatherCondition.thunderstorm:
        return Icons.thunderstorm_rounded;
      case WeatherCondition.unknown:
        return Icons.help_outline_rounded;
    }
  }

  static Color iconColor(WeatherCondition c, {bool isDay = true}) {
    if (c == WeatherCondition.clear && isDay) return const Color(0xFFFFC94D);
    if (c == WeatherCondition.partlyCloudy && isDay) {
      return const Color(0xFFFFE08A);
    }
    return Colors.white;
  }

  /// Full-screen background gradient for the city page.
  static List<Color> gradient(WeatherCondition c, {required bool isDay}) {
    if (!isDay) {
      return c.isWet
          ? const [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF334155)]
          : const [Color(0xFF0B1026), Color(0xFF1B2A5C), Color(0xFF3B3F8F)];
    }
    switch (c) {
      case WeatherCondition.clear:
        return const [Color(0xFF1D7FE0), Color(0xFF4FA8F5), Color(0xFF8CCBFF)];
      case WeatherCondition.partlyCloudy:
        return const [Color(0xFF3A7BD5), Color(0xFF6A9FD8), Color(0xFFA7C4E2)];
      case WeatherCondition.cloudy:
      case WeatherCondition.fog:
        return const [Color(0xFF5B6B7F), Color(0xFF7F8FA3), Color(0xFFAAB6C4)];
      case WeatherCondition.drizzle:
      case WeatherCondition.rain:
        return const [Color(0xFF34495E), Color(0xFF4F6D8A), Color(0xFF7593AF)];
      case WeatherCondition.thunderstorm:
        return const [Color(0xFF232526), Color(0xFF414345), Color(0xFF5D5F7A)];
      case WeatherCondition.snow:
        return const [Color(0xFF83A4D4), Color(0xFFA9C2E3), Color(0xFFD6E4F5)];
      case WeatherCondition.unknown:
        return const [Color(0xFF2563EB), Color(0xFF60A5FA), Color(0xFF93C5FD)];
    }
  }

  static Color aqiColor(int aqi) {
    if (aqi <= 50) return const Color(0xFF22C55E);
    if (aqi <= 100) return const Color(0xFFEAB308);
    if (aqi <= 150) return const Color(0xFFF97316);
    if (aqi <= 200) return const Color(0xFFEF4444);
    if (aqi <= 300) return const Color(0xFF9333EA);
    return const Color(0xFF7F1D1D);
  }
}
