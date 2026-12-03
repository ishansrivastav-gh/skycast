import 'package:skycast/features/settings/domain/app_settings.dart';

/// Pure conversion / formatting helpers. The API is always queried in metric
/// (°C, km/h), so the cache stays unit-independent and the UI converts.
class UnitConverter {
  UnitConverter._();

  static double celsiusToFahrenheit(double c) => c * 9 / 5 + 32;

  static double kmhToMph(double kmh) => kmh * 0.621371;

  static String temperature(double celsius, TemperatureUnit unit) {
    final value = unit == TemperatureUnit.celsius
        ? celsius
        : celsiusToFahrenheit(celsius);
    return '${value.round()}°';
  }

  static String windSpeed(double kmh, WindUnit unit) {
    return unit == WindUnit.kmh
        ? '${kmh.round()} km/h'
        : '${kmhToMph(kmh).round()} mph';
  }

  static const List<String> _compass = [
    'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW', //
  ];

  /// 0° = N, 45° = NE ... Handles negatives and values above 360.
  static String compassDirection(double degrees) {
    final normalized = ((degrees % 360) + 360) % 360;
    final index = ((normalized + 22.5) ~/ 45) % 8;
    return _compass[index];
  }

  /// Visibility comes in metres.
  static String visibility(double metres) {
    if (metres >= 1000) return '${(metres / 1000).toStringAsFixed(1)} km';
    return '${metres.round()} m';
  }
}
