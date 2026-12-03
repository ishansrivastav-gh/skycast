import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skycast/core/router/app_router.dart';
import 'package:skycast/core/theme/app_theme.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/settings/presentation/settings_providers.dart';

class SkyCastApp extends ConsumerWidget {
  const SkyCastApp({super.key});

  ThemeMode _toThemeMode(AppThemeMode mode) => switch (mode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    return MaterialApp.router(
      title: 'SkyCast',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _toThemeMode(themeMode),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
