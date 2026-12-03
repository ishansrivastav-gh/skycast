import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';
import 'package:skycast/features/weather/domain/usecases/find_best_work_window.dart';

/// Consecutive hours from 8 AM on 3 Dec 2026.
List<HourlyForecast> hoursFrom(List<int> rain, {List<double>? temps}) {
  final start = DateTime(2026, 12, 3, 8);
  return List.generate(
    rain.length,
    (i) => HourlyForecast(
      time: start.add(Duration(hours: i)),
      temperature: temps?[i] ?? 25,
      precipitationProbability: rain[i],
      weatherCode: 0,
      isDay: true,
    ),
  );
}

/// Brute-force O(n·k) reference used to validate the sliding window.
int bruteForceBestStart(FindBestWorkWindow f, List<HourlyForecast> h) {
  var best = double.infinity;
  var bestStart = 0;
  for (var s = 0; s + f.windowSize <= h.length; s++) {
    var sum = 0.0;
    for (var j = s; j < s + f.windowSize; j++) {
      sum += f.scoreOf(h[j]);
    }
    if (sum < best) {
      best = sum;
      bestStart = s;
    }
  }
  return bestStart;
}
