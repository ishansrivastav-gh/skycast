import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:skycast/core/errors/exceptions.dart';
import 'package:skycast/core/errors/failure.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/weather/data/datasources/weather_local_data_source.dart';
import 'package:skycast/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:skycast/features/weather/data/repositories/weather_repository_impl.dart';

import '../../fixtures/fixture_reader.dart';

class MockRemote extends Mock implements WeatherRemoteDataSource {}

class MockLocal extends Mock implements WeatherLocalDataSource {}

void main() {
  late MockRemote remote;
  late MockLocal local;
  late WeatherRepositoryImpl repo;
  final now = DateTime(2026, 12, 3, 13, 20);
  const city = City(id: 1, name: 'Chennai', latitude: 13.08, longitude: 80.27);
  final json = readJsonFixture('forecast.json');

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(DateTime(2000));
  });

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    repo =
        WeatherRepositoryImpl(remote: remote, local: local, clock: () => now);
    when(() => local.write(any(), any(), any())).thenAnswer((_) async {});
  });

  test('online: returns fresh data and caches the raw JSON', () async {
    when(() => remote.fetchForecast(any(), any()))
        .thenAnswer((_) async => json);

    final f = await repo.getForecast(city);

    expect(f.isFromCache, isFalse);
    expect(f.fetchedAt, now);
    verify(() => local.write(city.cacheKey, json, now)).called(1);
  });

  test('offline with cache: returns cached data flagged isFromCache', () async {
    final cachedAt = DateTime(2026, 12, 3, 9);
    when(() => remote.fetchForecast(any(), any()))
        .thenThrow(const NetworkException());
    when(() => local.read(city.cacheKey))
        .thenReturn(CachedForecast(json: json, fetchedAt: cachedAt));

    final f = await repo.getForecast(city);

    expect(f.isFromCache, isTrue);
    expect(f.fetchedAt, cachedAt);
  });

  test('offline without cache: throws NetworkFailure', () async {
    when(() => remote.fetchForecast(any(), any()))
        .thenThrow(const NetworkException());
    when(() => local.read(any())).thenReturn(null);

    await expectLater(repo.getForecast(city), throwsA(isA<NetworkFailure>()));
  });

  test('server error without cache: throws ServerFailure', () async {
    when(() => remote.fetchForecast(any(), any()))
        .thenThrow(const ServerException(statusCode: 500));
    when(() => local.read(any())).thenReturn(null);

    await expectLater(repo.getForecast(city), throwsA(isA<ServerFailure>()));
  });

  test('air quality failure returns null instead of throwing', () async {
    when(() => remote.fetchAirQuality(any(), any()))
        .thenThrow(const NetworkException());

    expect(await repo.getAirQuality(city), isNull);
  });
}
