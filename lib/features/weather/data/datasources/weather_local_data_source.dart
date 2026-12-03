import 'dart:convert';

import 'package:hive/hive.dart';

class CachedForecast {
  const CachedForecast({required this.json, required this.fetchedAt});

  final Map<String, dynamic> json;
  final DateTime fetchedAt;
}

/// Offline cache: stores the last raw API response per city.
abstract class WeatherLocalDataSource {
  CachedForecast? read(String cityKey);

  Future<void> write(
    String cityKey,
    Map<String, dynamic> json,
    DateTime fetchedAt,
  );
}

class WeatherLocalDataSourceImpl implements WeatherLocalDataSource {
  WeatherLocalDataSourceImpl(this._box);

  final Box<String> _box;

  @override
  CachedForecast? read(String cityKey) {
    final raw = _box.get(cityKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return CachedForecast(
        json: decoded['data'] as Map<String, dynamic>,
        fetchedAt: DateTime.parse(decoded['fetchedAt'] as String),
      );
    } catch (_) {
      return null; // Corrupt entry: behave as if nothing is cached.
    }
  }

  @override
  Future<void> write(
    String cityKey,
    Map<String, dynamic> json,
    DateTime fetchedAt,
  ) {
    return _box.put(
      cityKey,
      jsonEncode({'fetchedAt': fetchedAt.toIso8601String(), 'data': json}),
    );
  }
}
