import 'package:skycast/features/weather/domain/entities/air_quality.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';

/// Parses Open-Meteo JSON into domain entities.
///
/// The raw API JSON is what gets cached offline, so the same parser is used
/// for fresh and cached data (one code path, one set of tests).
class WeatherForecastModel {
  WeatherForecastModel._();

  /// Query parameters for the forecast endpoint (always metric).
  static Map<String, dynamic> queryFor(double latitude, double longitude) => {
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'is_day,precipitation,weather_code,surface_pressure,'
            'wind_speed_10m,wind_direction_10m',
        'hourly': 'temperature_2m,precipitation_probability,weather_code,'
            'is_day,visibility',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min,'
            'sunrise,sunset,uv_index_max,precipitation_probability_max',
        'forecast_days': 7,
        'timezone': 'auto',
      };

  static WeatherForecast fromApi(
    Map<String, dynamic> json, {
    required DateTime fetchedAt,
    bool isFromCache = false,
  }) {
    final current = json['current'] as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    return WeatherForecast(
      timezone: (json['timezone'] as String?) ?? '',
      current: CurrentWeather(
        time: DateTime.parse(current['time'] as String),
        temperature: _d(current['temperature_2m']),
        apparentTemperature: _d(current['apparent_temperature']),
        humidity: _i(current['relative_humidity_2m']),
        weatherCode: _i(current['weather_code']),
        isDay: _i(current['is_day']) == 1,
        windSpeed: _d(current['wind_speed_10m']),
        windDirection: _d(current['wind_direction_10m']),
        pressure: _d(current['surface_pressure']),
        precipitation: _d(current['precipitation']),
      ),
      hourly: _parseHourly(hourly),
      daily: _parseDaily(daily),
      fetchedAt: fetchedAt,
      isFromCache: isFromCache,
    );
  }

  static List<HourlyForecast> _parseHourly(Map<String, dynamic> h) {
    final times = (h['time'] as List).cast<String>();
    final temps = h['temperature_2m'] as List;
    final rain = h['precipitation_probability'] as List;
    final codes = h['weather_code'] as List;
    final isDay = h['is_day'] as List;
    final visibility = h['visibility'] as List?;

    return List.generate(times.length, (i) {
      return HourlyForecast(
        time: DateTime.parse(times[i]),
        temperature: _d(temps[i]),
        precipitationProbability: _i(rain[i]),
        weatherCode: _i(codes[i]),
        isDay: _i(isDay[i]) == 1,
        visibility: visibility == null || visibility[i] == null
            ? null
            : _d(visibility[i]),
      );
    });
  }

  static List<DailyForecast> _parseDaily(Map<String, dynamic> d) {
    final dates = (d['time'] as List).cast<String>();
    final codes = d['weather_code'] as List;
    final max = d['temperature_2m_max'] as List;
    final min = d['temperature_2m_min'] as List;
    final rain = d['precipitation_probability_max'] as List;
    final sunrise = (d['sunrise'] as List).cast<String>();
    final sunset = (d['sunset'] as List).cast<String>();
    final uv = d['uv_index_max'] as List;

    return List.generate(dates.length, (i) {
      return DailyForecast(
        date: DateTime.parse(dates[i]),
        weatherCode: _i(codes[i]),
        maxTemperature: _d(max[i]),
        minTemperature: _d(min[i]),
        precipitationProbability: _i(rain[i]),
        sunrise: DateTime.parse(sunrise[i]),
        sunset: DateTime.parse(sunset[i]),
        uvIndexMax: _d(uv[i]),
      );
    });
  }

  static AirQuality? airQualityFromApi(Map<String, dynamic> json) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) return null;
    final aqi = current['us_aqi'];
    if (aqi == null) return null;
    return AirQuality(
      usAqi: _i(aqi),
      pm25: current['pm2_5'] == null ? null : _d(current['pm2_5']),
    );
  }

  /// Open-Meteo sometimes returns null for a value (e.g. far-future hours).
  static double _d(Object? v) => v == null ? 0 : (v as num).toDouble();
  static int _i(Object? v) => v == null ? 0 : (v as num).round();
}
