import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:skycast/app.dart';
import 'package:skycast/core/storage/hive_boxes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveBoxes.init();

  runApp(
    ProviderScope(
      overrides: [
        weatherCacheBoxProvider
            .overrideWithValue(Hive.box<String>(HiveBoxes.weatherCache)),
        prefsBoxProvider.overrideWithValue(Hive.box<String>(HiveBoxes.prefs)),
      ],
      child: const SkyCastApp(),
    ),
  );
}
