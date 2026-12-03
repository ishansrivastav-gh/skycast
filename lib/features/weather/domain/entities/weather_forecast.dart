import 'package:equatable/equatable.dart';
import 'package:skycast/features/weather/domain/entities/weather_condition.dart';

/// All temperatures are °C, wind km/h, pressure hPa, visibility metres.
/// Times are local to the forecast location (Open-Meteo `timezone=auto`).
class CurrentWeather extends Equatable {
  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.weatherCode,
    required this.isDay,
    required this.windSpeed,
    required this.windDirection,
    required this.pressure,
    required this.precipitation,
  });

  final DateTime time;
  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final int weatherCode;
  final bool isDay;
  final double windSpeed;
  final double windDirection;
  final double pressure;
  final double precipitation;

  WeatherCondition get condition => WeatherCondition.fromWmoCode(weatherCode);
  String get description => describeWmoCode(weatherCode);

  @override
  List<Object?> get props => [
        time,
        temperature,
        apparentTemperature,
        humidity,
        weatherCode,
        isDay,
        windSpeed,
        windDirection,
        pressure,
        precipitation,
      ];
}

class HourlyForecast extends Equatable {
  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.precipitationProbability,
    required this.weatherCode,
    required this.isDay,
    this.visibility,
  });

  final DateTime time;
  final double temperature;

  /// 0-100.
  final int precipitationProbability;
  final int weatherCode;
  final bool isDay;
  final double? visibility;

  WeatherCondition get condition => WeatherCondition.fromWmoCode(weatherCode);

  @override
  List<Object?> get props =>
      [time, temperature, precipitationProbability, weatherCode, isDay];
}

class DailyForecast extends Equatable {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemperature,
    required this.minTemperature,
    required this.precipitationProbability,
    required this.sunrise,
    required this.sunset,
    required this.uvIndexMax,
  });

  final DateTime date;
  final int weatherCode;
  final double maxTemperature;
  final double minTemperature;
  final int precipitationProbability;
  final DateTime sunrise;
  final DateTime sunset;
  final double uvIndexMax;

  WeatherCondition get condition => WeatherCondition.fromWmoCode(weatherCode);

  @override
  List<Object?> get props =>
      [date, weatherCode, maxTemperature, minTemperature];
}

class WeatherForecast extends Equatable {
  const WeatherForecast({
    required this.timezone,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
    this.isFromCache = false,
  });

  final String timezone;
  final CurrentWeather current;

  /// Full hourly series returned by the API (past hours of today included).
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  /// When the data was downloaded (device time).
  final DateTime fetchedAt;

  /// True when the network failed and this came from the offline cache.
  final bool isFromCache;

  /// Hours starting from the current hour at the location.
  List<HourlyForecast> upcomingHours([int count = 24]) {
    final now = current.time;
    final startOfHour = DateTime(now.year, now.month, now.day, now.hour);
    return hourly
        .where((h) => !h.time.isBefore(startOfHour))
        .take(count)
        .toList();
  }

  DailyForecast? get today => daily.isEmpty ? null : daily.first;

  /// Visibility for the current hour (Open-Meteo only provides it hourly).
  double? get currentVisibility {
    final upcoming = upcomingHours(1);
    return upcoming.isEmpty ? null : upcoming.first.visibility;
  }

  WeatherForecast copyWith({bool? isFromCache, DateTime? fetchedAt}) {
    return WeatherForecast(
      timezone: timezone,
      current: current,
      hourly: hourly,
      daily: daily,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props =>
      [timezone, current, hourly, daily, fetchedAt, isFromCache];
}
