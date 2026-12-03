import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skycast/core/storage/hive_boxes.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/core/network/dio_client.dart';
import 'package:skycast/features/weather/data/datasources/weather_local_data_source.dart';
import 'package:skycast/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:skycast/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:skycast/features/weather/domain/entities/air_quality.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';
import 'package:skycast/features/weather/domain/repositories/weather_repository.dart';
import 'package:skycast/features/weather/domain/usecases/find_best_work_window.dart';
import 'package:skycast/features/weather/domain/usecases/get_forecast.dart';
import 'package:skycast/features/weather/domain/usecases/get_rain_alert.dart';

// ---------------------------------------------------------------------------
// Dependency wiring (data -> domain)
// ---------------------------------------------------------------------------

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => WeatherRepositoryImpl(
    remote: WeatherRemoteDataSourceImpl(ref.watch(dioProvider)),
    local: WeatherLocalDataSourceImpl(ref.watch(weatherCacheBoxProvider)),
  ),
);

final getForecastProvider = Provider<GetForecast>(
  (ref) => GetForecast(ref.watch(weatherRepositoryProvider)),
);

final getAirQualityProvider = Provider<GetAirQuality>(
  (ref) => GetAirQuality(ref.watch(weatherRepositoryProvider)),
);

final findBestWorkWindowProvider =
    Provider<FindBestWorkWindow>((ref) => const FindBestWorkWindow());

final getRainAlertProvider =
    Provider<GetRainAlert>((ref) => const GetRainAlert());

// ---------------------------------------------------------------------------
// State (one entry per city; kept alive so swiping pages doesn't refetch)
// ---------------------------------------------------------------------------

final forecastProvider = FutureProvider.family<WeatherForecast, City>(
  (ref, city) => ref.watch(getForecastProvider)(city),
);

final airQualityProvider = FutureProvider.family<AirQuality?, City>(
  (ref, city) => ref.watch(getAirQualityProvider)(city),
);

/// Best 3-hour outdoor work window within the next 12 hours.
final workWindowProvider =
    Provider.family<WorkWindow?, WeatherForecast>((ref, forecast) {
  return ref.watch(findBestWorkWindowProvider)(forecast.upcomingHours(12));
});

final rainAlertProvider =
    Provider.family<RainAlert?, WeatherForecast>((ref, forecast) {
  return ref.watch(getRainAlertProvider)(forecast.upcomingHours(6));
});
