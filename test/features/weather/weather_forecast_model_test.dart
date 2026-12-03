import 'package:flutter_test/flutter_test.dart';
import 'package:skycast/features/weather/data/models/weather_forecast_model.dart';
import 'package:skycast/features/weather/domain/entities/air_quality.dart';
import 'package:skycast/features/weather/domain/entities/weather_condition.dart';

import '../../fixtures/fixture_reader.dart';

void main() {
  final fetchedAt = DateTime(2026, 12, 3, 13, 20);

  test('parses current, hourly and daily data', () {
    final f = WeatherForecastModel.fromApi(
      readJsonFixture('forecast.json'),
      fetchedAt: fetchedAt,
    );

    expect(f.timezone, 'Asia/Kolkata');
    expect(f.current.temperature, 29.4);
    expect(f.current.humidity, 72);
    expect(f.current.isDay, isTrue);
    expect(f.current.condition, WeatherCondition.partlyCloudy);
    expect(f.hourly, hasLength(48));
    expect(f.daily, hasLength(7));
    expect(f.daily.first.sunrise, DateTime(2026, 12, 3, 6, 12));
    expect(f.isFromCache, isFalse);
    expect(f.fetchedAt, fetchedAt);
  });

  test('null values in the API are tolerated', () {
    final f = WeatherForecastModel.fromApi(
      readJsonFixture('forecast.json'),
      fetchedAt: fetchedAt,
    );
    expect(f.hourly.last.visibility, isNull);
  });

  test('upcomingHours starts at the current hour', () {
    final f = WeatherForecastModel.fromApi(
      readJsonFixture('forecast.json'),
      fetchedAt: fetchedAt,
    );
    final next = f.upcomingHours(24);
    expect(next.first.time, DateTime(2026, 12, 3, 13));
    expect(next, hasLength(24));
  });

  test('parses air quality and maps the AQI band', () {
    final aq = WeatherForecastModel.airQualityFromApi({
      'current': {'us_aqi': 132, 'pm2_5': 48.2},
    })!;
    expect(aq.usAqi, 132);
    expect(aq.level, AqiLevel.sensitive);
    expect(WeatherForecastModel.airQualityFromApi({}), isNull);
  });

  test('WMO codes map to conditions', () {
    expect(WeatherCondition.fromWmoCode(0), WeatherCondition.clear);
    expect(WeatherCondition.fromWmoCode(3), WeatherCondition.cloudy);
    expect(WeatherCondition.fromWmoCode(63), WeatherCondition.rain);
    expect(WeatherCondition.fromWmoCode(81), WeatherCondition.rain);
    expect(WeatherCondition.fromWmoCode(95), WeatherCondition.thunderstorm);
    expect(WeatherCondition.fromWmoCode(1234), WeatherCondition.unknown);
  });
}
