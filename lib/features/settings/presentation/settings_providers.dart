import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skycast/core/storage/hive_boxes.dart';
import 'package:skycast/features/settings/data/settings_repository.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(prefsBoxProvider)),
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }

  Future<void> setTemperatureUnit(TemperatureUnit unit) =>
      _update(state.copyWith(temperatureUnit: unit));

  Future<void> setWindUnit(WindUnit unit) =>
      _update(state.copyWith(windUnit: unit));

  Future<void> setThemeMode(AppThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  Future<void> setUseDeviceLocation(bool value) =>
      _update(state.copyWith(useDeviceLocation: value));
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
