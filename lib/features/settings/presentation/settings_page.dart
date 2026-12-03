import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/settings/presentation/settings_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall
                ?.copyWith(color: theme.colorScheme.primary),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          section('Units'),
          ListTile(
            title: const Text('Temperature'),
            trailing: SegmentedButton<TemperatureUnit>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                    value: TemperatureUnit.celsius, label: Text('°C')),
                ButtonSegment(
                  value: TemperatureUnit.fahrenheit,
                  label: Text('°F'),
                ),
              ],
              selected: {s.temperatureUnit},
              onSelectionChanged: (v) => n.setTemperatureUnit(v.first),
            ),
          ),
          ListTile(
            title: const Text('Wind speed'),
            trailing: SegmentedButton<WindUnit>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: WindUnit.kmh, label: Text('km/h')),
                ButtonSegment(value: WindUnit.mph, label: Text('mph')),
              ],
              selected: {s.windUnit},
              onSelectionChanged: (v) => n.setWindUnit(v.first),
            ),
          ),
          section('Appearance'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<AppThemeMode>(
              segments: const [
                ButtonSegment(
                  value: AppThemeMode.system,
                  icon: Icon(Icons.brightness_auto_rounded),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: AppThemeMode.light,
                  icon: Icon(Icons.light_mode_rounded),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: AppThemeMode.dark,
                  icon: Icon(Icons.dark_mode_rounded),
                  label: Text('Dark'),
                ),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => n.setThemeMode(v.first),
            ),
          ),
          section('Location'),
          SwitchListTile(
            title: const Text('Use my location'),
            subtitle:
                const Text('Show weather for where you are as the first page'),
            value: s.useDeviceLocation,
            onChanged: n.setUseDeviceLocation,
          ),
          section('About'),
          const ListTile(
            leading: Icon(Icons.cloud_outlined),
            title: Text('Weather data'),
            subtitle: Text('Open-Meteo.com (CC BY 4.0) · no API key needed'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline_rounded),
            title: Text('SkyCast'),
            subtitle:
                Text('Version 1.0.0 · Flutter · Riverpod · Clean Architecture'),
          ),
        ],
      ),
    );
  }
}
