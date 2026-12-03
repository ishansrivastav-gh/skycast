import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skycast/core/errors/failure.dart';
import 'package:skycast/core/widgets/state_message.dart';
import 'package:skycast/features/location/presentation/location_providers.dart';
import 'package:skycast/features/settings/presentation/settings_providers.dart';
import 'package:skycast/features/weather/presentation/pages/city_weather_page.dart';
import 'package:skycast/features/weather/presentation/widgets/loading_skeleton.dart';
import 'package:skycast/features/weather/presentation/widgets/weather_background.dart';

/// First home page when "Use my location" is on. Resolves GPS, then shows
/// the normal [CityWeatherPage]. Each permission problem gets its own fix.
class LocationWeatherPage extends ConsumerWidget {
  const LocationWeatherPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(currentLocationProvider);

    return location.when(
      data: (city) => CityWeatherPage(city: city),
      loading: () => const WeatherBackground(child: WeatherLoadingSkeleton()),
      error: (error, _) {
        final repo = ref.read(locationRepositoryProvider);
        void retry() => ref.invalidate(currentLocationProvider);
        void turnOff() =>
            ref.read(settingsProvider.notifier).setUseDeviceLocation(false);

        String title = 'Location unavailable';
        String? actionLabel = 'Try again';
        VoidCallback? action = retry;

        if (error is LocationFailure) {
          switch (error.reason) {
            case LocationFailureReason.serviceDisabled:
              title = 'GPS is off';
              actionLabel = 'Open location settings';
              action = () async {
                await repo.openLocationSettings();
                retry();
              };
            case LocationFailureReason.deniedForever:
              title = 'Permission blocked';
              actionLabel = 'Open app settings';
              action = () async {
                await repo.openAppSettings();
                retry();
              };
            case LocationFailureReason.denied:
              title = 'Permission needed';
              actionLabel = 'Allow location';
            case LocationFailureReason.timeout:
              break;
          }
        }

        return WeatherBackground(
          child: StateMessage(
            onDark: true,
            icon: Icons.location_off_rounded,
            title: title,
            message: error is Failure ? error.message : error.toString(),
            actionLabel: actionLabel,
            onAction: action,
            secondaryActionLabel: 'Don\'t use my location',
            onSecondaryAction: turnOff,
          ),
        );
      },
    );
  }
}
