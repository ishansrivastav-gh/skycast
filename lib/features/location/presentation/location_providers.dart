import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/location/data/location_repository_impl.dart';
import 'package:skycast/features/location/domain/location_repository.dart';

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => LocationRepositoryImpl(),
);

final getCurrentLocationProvider = Provider<GetCurrentLocation>(
  (ref) => GetCurrentLocation(ref.watch(locationRepositoryProvider)),
);

/// Device location. Invalidate to retry (e.g. after granting permission).
final currentLocationProvider = FutureProvider<City>(
  (ref) => ref.watch(getCurrentLocationProvider)(),
);
