import 'package:skycast/features/cities/domain/entities/city.dart';

abstract class LocationRepository {
  /// Returns the device location as a [City]. Throws a `LocationFailure`
  /// (service disabled / denied / denied forever / timeout).
  Future<City> getCurrentLocation();

  Future<void> openAppSettings();
  Future<void> openLocationSettings();
}

class GetCurrentLocation {
  const GetCurrentLocation(this._repository);

  final LocationRepository _repository;

  Future<City> call() => _repository.getCurrentLocation();
}
