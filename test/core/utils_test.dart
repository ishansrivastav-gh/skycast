import 'package:flutter_test/flutter_test.dart';
import 'package:skycast/core/utils/date_formatters.dart';
import 'package:skycast/core/utils/debouncer.dart';
import 'package:skycast/core/utils/unit_converter.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';

void main() {
  group('UnitConverter', () {
    test('temperature conversion and formatting', () {
      expect(UnitConverter.celsiusToFahrenheit(0), 32);
      expect(UnitConverter.celsiusToFahrenheit(100), 212);
      expect(UnitConverter.temperature(21.6, TemperatureUnit.celsius), '22°');
      expect(UnitConverter.temperature(20, TemperatureUnit.fahrenheit), '68°');
    });

    test('wind speed', () {
      expect(UnitConverter.windSpeed(10, WindUnit.kmh), '10 km/h');
      expect(UnitConverter.windSpeed(100, WindUnit.mph), '62 mph');
    });

    test('compass direction, including wrap-around', () {
      expect(UnitConverter.compassDirection(0), 'N');
      expect(UnitConverter.compassDirection(44), 'NE');
      expect(UnitConverter.compassDirection(180), 'S');
      expect(UnitConverter.compassDirection(350), 'N');
      expect(UnitConverter.compassDirection(-90), 'W');
      expect(UnitConverter.compassDirection(450), 'E');
    });

    test('visibility', () {
      expect(UnitConverter.visibility(24140), '24.1 km');
      expect(UnitConverter.visibility(800), '800 m');
    });
  });

  group('DateFormatters', () {
    final now = DateTime(2026, 12, 3, 13);

    test('day labels', () {
      expect(DateFormatters.dayLabel(DateTime(2026, 12, 3), now), 'Today');
      expect(DateFormatters.dayLabel(DateTime(2026, 12, 4), now), 'Tomorrow');
      expect(DateFormatters.dayLabel(DateTime(2026, 12, 6), now), 'Sun');
    });

    test('relative time', () {
      expect(DateFormatters.relative(now, now), 'just now');
      expect(
        DateFormatters.relative(now.subtract(const Duration(minutes: 5)), now),
        '5 min ago',
      );
      expect(
        DateFormatters.relative(now.subtract(const Duration(hours: 2)), now),
        '2 h ago',
      );
    });
  });

  group('Debouncer', () {
    test('runs only the last call after the delay', () async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 50));
      final calls = <int>[];
      for (var i = 0; i < 5; i++) {
        debouncer.run(() => calls.add(i));
      }
      expect(calls, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(calls, [4]);
    });
  });

  group('AppSettings', () {
    test('JSON round trip and safe defaults', () {
      const s = AppSettings(
        temperatureUnit: TemperatureUnit.fahrenheit,
        windUnit: WindUnit.mph,
        themeMode: AppThemeMode.dark,
        useDeviceLocation: true,
      );
      expect(AppSettings.fromJson(s.toJson()), s);
      expect(AppSettings.fromJson(const {'themeMode': 'bogus'}),
          const AppSettings());
    });
  });
}
