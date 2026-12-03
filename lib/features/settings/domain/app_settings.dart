import 'package:equatable/equatable.dart';

enum TemperatureUnit { celsius, fahrenheit }

enum WindUnit { kmh, mph }

/// Kept independent of Flutter's ThemeMode so the domain has no Flutter import.
enum AppThemeMode { system, light, dark }

class AppSettings extends Equatable {
  const AppSettings({
    this.temperatureUnit = TemperatureUnit.celsius,
    this.windUnit = WindUnit.kmh,
    this.themeMode = AppThemeMode.system,
    this.useDeviceLocation = false,
  });

  final TemperatureUnit temperatureUnit;
  final WindUnit windUnit;
  final AppThemeMode themeMode;
  final bool useDeviceLocation;

  AppSettings copyWith({
    TemperatureUnit? temperatureUnit,
    WindUnit? windUnit,
    AppThemeMode? themeMode,
    bool? useDeviceLocation,
  }) {
    return AppSettings(
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      windUnit: windUnit ?? this.windUnit,
      themeMode: themeMode ?? this.themeMode,
      useDeviceLocation: useDeviceLocation ?? this.useDeviceLocation,
    );
  }

  Map<String, dynamic> toJson() => {
        'temperatureUnit': temperatureUnit.name,
        'windUnit': windUnit.name,
        'themeMode': themeMode.name,
        'useDeviceLocation': useDeviceLocation,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    T byName<T extends Enum>(List<T> values, Object? name, T fallback) {
      for (final v in values) {
        if (v.name == name) return v;
      }
      return fallback;
    }

    return AppSettings(
      temperatureUnit: byName(
        TemperatureUnit.values,
        json['temperatureUnit'],
        TemperatureUnit.celsius,
      ),
      windUnit: byName(WindUnit.values, json['windUnit'], WindUnit.kmh),
      themeMode:
          byName(AppThemeMode.values, json['themeMode'], AppThemeMode.system),
      useDeviceLocation: json['useDeviceLocation'] == true,
    );
  }

  @override
  List<Object?> get props =>
      [temperatureUnit, windUnit, themeMode, useDeviceLocation];
}
