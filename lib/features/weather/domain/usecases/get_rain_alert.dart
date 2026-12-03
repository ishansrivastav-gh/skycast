import 'package:equatable/equatable.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';

class RainAlert extends Equatable {
  const RainAlert({required this.hoursFromNow, required this.probability});

  /// 0 means "this hour".
  final int hoursFromNow;
  final int probability;

  String get message => hoursFromNow == 0
      ? 'Rain likely now ($probability%) - carry a raincoat'
      : 'Rain likely in $hoursFromNow h ($probability%) - carry a raincoat';

  @override
  List<Object?> get props => [hoursFromNow, probability];
}

/// Returns the first hour within [lookAheadHours] whose rain chance is at
/// least [threshold]%, or null if it should stay dry.
class GetRainAlert {
  const GetRainAlert({this.lookAheadHours = 6, this.threshold = 60});

  final int lookAheadHours;
  final int threshold;

  RainAlert? call(List<HourlyForecast> upcomingHours) {
    final limit = upcomingHours.length < lookAheadHours
        ? upcomingHours.length
        : lookAheadHours;
    for (var i = 0; i < limit; i++) {
      final p = upcomingHours[i].precipitationProbability;
      if (p >= threshold) return RainAlert(hoursFromNow: i, probability: p);
    }
    return null;
  }
}
