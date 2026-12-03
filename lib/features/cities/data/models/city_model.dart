import 'package:skycast/features/cities/domain/entities/city.dart';

class CityModel {
  CityModel._();

  /// Parses one result of the Open-Meteo geocoding API.
  static City fromGeocoding(Map<String, dynamic> json) => City(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        region: json['admin1'] as String?,
        country: json['country'] as String?,
      );

  static Map<String, dynamic> toJson(City c) => {
        'id': c.id,
        'name': c.name,
        'latitude': c.latitude,
        'longitude': c.longitude,
        'region': c.region,
        'country': c.country,
      };

  static City fromJson(Map<String, dynamic> json) => City(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        region: json['region'] as String?,
        country: json['country'] as String?,
      );
}
