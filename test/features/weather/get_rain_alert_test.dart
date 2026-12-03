import 'package:flutter_test/flutter_test.dart';
import 'package:skycast/features/weather/domain/usecases/get_rain_alert.dart';

import '../../fixtures/hourly_helpers.dart';

void main() {
  const alert = GetRainAlert(); // 6 h look-ahead, 60% threshold

  test('no alert when every hour is below the threshold', () {
    expect(alert(hoursFrom([10, 20, 59, 30, 0, 5])), isNull);
  });

  test('reports the first rainy hour', () {
    final a = alert(hoursFrom([10, 20, 70, 90, 0, 0]))!;
    expect(a.hoursFromNow, 2);
    expect(a.probability, 70);
    expect(a.message, contains('in 2 h'));
  });

  test('rain right now', () {
    final a = alert(hoursFrom([75, 10]))!;
    expect(a.hoursFromNow, 0);
    expect(a.message, contains('now'));
  });

  test('ignores rain beyond the look-ahead window', () {
    expect(alert(hoursFrom([0, 0, 0, 0, 0, 0, 95])), isNull);
  });
}
