import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/weather/domain/entities/air_quality.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';

abstract class WeatherRepository {
  /// Network first; falls back to the offline cache (with
  /// `isFromCache: true`). Throws a `Failure` if neither is available.
  Future<WeatherForecast> getForecast(City city);

  /// Optional extra: returns null instead of throwing if unavailable.
  Future<AirQuality?> getAirQuality(City city);
}
