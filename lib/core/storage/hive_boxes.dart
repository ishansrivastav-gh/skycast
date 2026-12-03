import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Hive box names. Values are stored as JSON strings, so no TypeAdapters or
/// code generation are needed.
class HiveBoxes {
  HiveBoxes._();

  static const String weatherCache = 'weather_cache';
  static const String prefs = 'prefs';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(weatherCache),
      Hive.openBox<String>(prefs),
    ]);
  }
}

/// Overridden in `main.dart` after the boxes are opened (and in tests).
final weatherCacheBoxProvider = Provider<Box<String>>(
  (ref) => throw UnimplementedError('weatherCacheBoxProvider not overridden'),
);

final prefsBoxProvider = Provider<Box<String>>(
  (ref) => throw UnimplementedError('prefsBoxProvider not overridden'),
);
