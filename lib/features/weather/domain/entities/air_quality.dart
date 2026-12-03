import 'package:equatable/equatable.dart';

enum AqiLevel {
  good('Good'),
  moderate('Moderate'),
  sensitive('Unhealthy for sensitive groups'),
  unhealthy('Unhealthy'),
  veryUnhealthy('Very unhealthy'),
  hazardous('Hazardous');

  const AqiLevel(this.label);
  final String label;

  /// US EPA AQI bands.
  static AqiLevel fromUsAqi(int aqi) {
    if (aqi <= 50) return good;
    if (aqi <= 100) return moderate;
    if (aqi <= 150) return sensitive;
    if (aqi <= 200) return unhealthy;
    if (aqi <= 300) return veryUnhealthy;
    return hazardous;
  }
}

class AirQuality extends Equatable {
  const AirQuality({required this.usAqi, this.pm25});

  final int usAqi;
  final double? pm25;

  AqiLevel get level => AqiLevel.fromUsAqi(usAqi);

  @override
  List<Object?> get props => [usAqi, pm25];
}
