import 'package:flutter/foundation.dart';
import 'package:skycast/core/errors/exceptions.dart';
import 'package:skycast/core/errors/failure.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/weather/data/datasources/weather_local_data_source.dart';
import 'package:skycast/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:skycast/features/weather/data/models/weather_forecast_model.dart';
import 'package:skycast/features/weather/domain/entities/air_quality.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';
import 'package:skycast/features/weather/domain/repositories/weather_repository.dart';

/// Network-first with offline fallback:
/// 1. Try the API. On success, cache the raw JSON and return fresh data.
/// 2. On a network/server error, return the cached copy flagged
///    `isFromCache` so the UI can show "Offline · updated 2 h ago".
/// 3. Nothing cached -> throw a [Failure] the UI can display.
class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl({
    required WeatherRemoteDataSource remote,
    required WeatherLocalDataSource local,
    DateTime Function()? clock,
  })  : _remote = remote,
        _local = local,
        _clock = clock ?? DateTime.now;

  final WeatherRemoteDataSource _remote;
  final WeatherLocalDataSource _local;
  final DateTime Function() _clock;

  @override
  Future<WeatherForecast> getForecast(City city) async {
    try {
      final json = await _remote.fetchForecast(city.latitude, city.longitude);
      final fetchedAt = _clock();
      final forecast = WeatherForecastModel.fromApi(json, fetchedAt: fetchedAt);
      try {
        await _local.write(city.cacheKey, json, fetchedAt);
      } catch (e) {
        debugPrint('Cache write failed: $e'); // Not fatal.
      }
      return forecast;
    } on NetworkException {
      return _fromCacheOr(city, const NetworkFailure());
    } on ServerException catch (e) {
      return _fromCacheOr(city, ServerFailure(_serverMessage(e)));
    } on TypeError {
      return _fromCacheOr(
          city, const ServerFailure('Unexpected data from server.'));
    } on FormatException {
      return _fromCacheOr(
          city, const ServerFailure('Unexpected data from server.'));
    }
  }

  WeatherForecast _fromCacheOr(City city, Failure failure) {
    final cached = _local.read(city.cacheKey);
    if (cached == null) throw failure;
    try {
      return WeatherForecastModel.fromApi(
        cached.json,
        fetchedAt: cached.fetchedAt,
        isFromCache: true,
      );
    } catch (_) {
      throw failure;
    }
  }

  String _serverMessage(ServerException e) =>
      'Weather service error (${e.statusCode ?? '-'}): ${e.message}';

  @override
  Future<AirQuality?> getAirQuality(City city) async {
    try {
      final json = await _remote.fetchAirQuality(city.latitude, city.longitude);
      return WeatherForecastModel.airQualityFromApi(json);
    } catch (_) {
      return null; // Optional data: never break the screen for it.
    }
  }
}
