import 'package:equatable/equatable.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';

/// The best block of consecutive hours to work outdoors.
class WorkWindow extends Equatable {
  const WorkWindow({
    required this.start,
    required this.end,
    required this.averageRainChance,
    required this.averageTemperature,
  });

  final DateTime start;

  /// Exclusive end (start of the hour after the window).
  final DateTime end;
  final double averageRainChance;
  final double averageTemperature;

  @override
  List<Object?> get props =>
      [start, end, averageRainChance, averageTemperature];
}

/// "Gig Work Planner": finds the [windowSize]-hour block in [hours] with the
/// lowest discomfort score, using a **sliding window** in O(n) time and O(1)
/// extra space (instead of re-summing every window, which is O(n·k)).
///
/// Score per hour = rain chance (0-100) + temperature penalty, where the
/// penalty grows by [heatPenaltyPerDegree] for every °C outside the
/// comfortable band [comfortMin, comfortMax]. Lower is better.
/// Ties keep the earliest window.
class FindBestWorkWindow {
  const FindBestWorkWindow({
    this.windowSize = 3,
    this.comfortMin = 18,
    this.comfortMax = 32,
    this.heatPenaltyPerDegree = 5,
  });

  final int windowSize;
  final double comfortMin;
  final double comfortMax;
  final double heatPenaltyPerDegree;

  double scoreOf(HourlyForecast h) {
    double penalty = 0;
    if (h.temperature < comfortMin) {
      penalty = (comfortMin - h.temperature) * heatPenaltyPerDegree;
    } else if (h.temperature > comfortMax) {
      penalty = (h.temperature - comfortMax) * heatPenaltyPerDegree;
    }
    return h.precipitationProbability + penalty;
  }

  /// [hours] must be consecutive and sorted by time. Returns null when there
  /// are fewer hours than [windowSize].
  WorkWindow? call(List<HourlyForecast> hours) {
    final k = windowSize;
    if (k <= 0 || hours.length < k) return null;

    // First window.
    double windowScore = 0;
    for (var i = 0; i < k; i++) {
      windowScore += scoreOf(hours[i]);
    }
    double bestScore = windowScore;
    int bestStart = 0;

    // Slide: add the hour entering, subtract the hour leaving.
    for (var end = k; end < hours.length; end++) {
      windowScore += scoreOf(hours[end]) - scoreOf(hours[end - k]);
      if (windowScore < bestScore) {
        bestScore = windowScore;
        bestStart = end - k + 1;
      }
    }

    final window = hours.sublist(bestStart, bestStart + k);
    final rain =
        window.fold<double>(0, (s, h) => s + h.precipitationProbability) / k;
    final temp = window.fold<double>(0, (s, h) => s + h.temperature) / k;
    return WorkWindow(
      start: window.first.time,
      end: window.last.time.add(const Duration(hours: 1)),
      averageRainChance: rain,
      averageTemperature: temp,
    );
  }
}
