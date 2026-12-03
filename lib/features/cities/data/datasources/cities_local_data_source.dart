import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:skycast/features/cities/data/models/city_model.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';

/// Saved cities and recent searches, stored as JSON lists in the prefs box.
abstract class CitiesLocalDataSource {
  List<City> readSaved();
  Future<void> writeSaved(List<City> cities);
  List<City> readRecent();
  Future<void> writeRecent(List<City> cities);
}

class CitiesLocalDataSourceImpl implements CitiesLocalDataSource {
  CitiesLocalDataSourceImpl(this._box);

  static const String _savedKey = 'saved_cities';
  static const String _recentKey = 'recent_searches';
  final Box<String> _box;

  List<City> _read(String key) {
    final raw = _box.get(key);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map(CityModel.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _write(String key, List<City> cities) =>
      _box.put(key, jsonEncode(cities.map(CityModel.toJson).toList()));

  @override
  List<City> readSaved() => _read(_savedKey);

  @override
  Future<void> writeSaved(List<City> cities) => _write(_savedKey, cities);

  @override
  List<City> readRecent() => _read(_recentKey);

  @override
  Future<void> writeRecent(List<City> cities) => _write(_recentKey, cities);
}
