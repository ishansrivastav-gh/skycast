import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:skycast/core/errors/failure.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/location/domain/location_repository.dart';

/// Geolocator-backed implementation. Handles every permission state so the
/// UI can show the right message and action.
class LocationRepositoryImpl implements LocationRepository {
  @override
  Future<City> getCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
        LocationFailureReason.serviceDisabled,
        'Location services are turned off. Turn on GPS to use your location.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(
        LocationFailureReason.denied,
        'Location permission was denied.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        LocationFailureReason.deniedForever,
        'Location permission is permanently denied. Enable it in app settings.',
      );
    }

    try {
      // City-level accuracy is enough for weather and saves battery.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return City.currentLocation(position.latitude, position.longitude);
    } on TimeoutException {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        return City.currentLocation(last.latitude, last.longitude);
      }
      throw const LocationFailure(
        LocationFailureReason.timeout,
        'Could not get your location. Please try again.',
      );
    }
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
