import 'package:equatable/equatable.dart';

/// A place we can show weather for: a search result, a saved city, or the
/// device's current location.
class City extends Equatable {
  const City({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
    this.isCurrentLocation = false,
  });

  /// Geocoding id (0 for the device location).
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String? region;
  final String? country;
  final bool isCurrentLocation;

  factory City.currentLocation(double latitude, double longitude) => City(
        id: 0,
        name: 'My location',
        latitude: latitude,
        longitude: longitude,
        isCurrentLocation: true,
      );

  /// "Tamil Nadu, India".
  String get subtitle =>
      [region, country].where((s) => s != null && s.isNotEmpty).join(', ');

  /// Stable key for caching (≈1 km precision).
  String get cacheKey =>
      '${latitude.toStringAsFixed(2)},${longitude.toStringAsFixed(2)}';

  @override
  List<Object?> get props => [id, cacheKey, isCurrentLocation];
}
