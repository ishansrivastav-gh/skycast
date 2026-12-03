import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';

/// Persists [AppSettings] as a JSON string in the prefs box.
class SettingsRepository {
  SettingsRepository(this._box);

  static const String _key = 'settings';
  final Box<String> _box;

  AppSettings load() {
    final raw = _box.get(_key);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings settings) =>
      _box.put(_key, jsonEncode(settings.toJson()));
}
