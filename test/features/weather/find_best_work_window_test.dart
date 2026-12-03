import 'package:flutter_test/flutter_test.dart';
import 'package:skycast/features/weather/domain/usecases/find_best_work_window.dart';

import '../../fixtures/hourly_helpers.dart';

void main() {
  const finder = FindBestWorkWindow();

  test('returns null when there are fewer hours than the window', () {
    expect(finder(hoursFrom([10, 20])), isNull);
    expect(finder(const []), isNull);
  });

  test('finds the driest 3-hour block', () {
    // Hours:     8   9  10  11  12  13  14  15
    final hours = hoursFrom([90, 80, 70, 10, 0, 5, 60, 90]);
    final w = finder(hours)!;
    expect(w.start, DateTime(2026, 12, 3, 11));
    expect(w.end, DateTime(2026, 12, 3, 14)); // exclusive end
    expect(w.averageRainChance, closeTo(5, 0.001));
  });

  test('penalises uncomfortable heat even when it is dry', () {
    // First block is dry but 40°C; second block has 10% rain at 26°C.
    final hours = hoursFrom(
      [0, 0, 0, 10, 10, 10],
      temps: [40, 40, 40, 26, 26, 26],
    );
    final w = finder(hours)!;
    expect(w.start, DateTime(2026, 12, 3, 11));
  });

  test('keeps the earliest window on ties', () {
    final w = finder(hoursFrom([10, 10, 10, 10, 10, 10]))!;
    expect(w.start, DateTime(2026, 12, 3, 8));
  });

  test('window equal to list length returns the whole list', () {
    final w = finder(hoursFrom([30, 40, 50]))!;
    expect(w.start, DateTime(2026, 12, 3, 8));
    expect(w.averageRainChance, closeTo(40, 0.001));
  });

  test('matches a brute-force search on varied data', () {
    final rain = [55, 12, 80, 3, 7, 9, 64, 22, 18, 5, 91, 40];
    final temps = <double>[17.0, 22, 35, 28, 30, 31, 24, 19, 15, 26, 33, 29];
    final hours = hoursFrom(rain, temps: temps);
    final w = finder(hours)!;
    final expected = bruteForceBestStart(finder, hours);
    expect(w.start, hours[expected].time);
  });
}
