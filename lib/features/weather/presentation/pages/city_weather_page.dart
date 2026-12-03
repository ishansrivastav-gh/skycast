import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skycast/core/errors/failure.dart';
import 'package:skycast/core/widgets/state_message.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/settings/domain/app_settings.dart';
import 'package:skycast/features/settings/presentation/settings_providers.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';
import 'package:skycast/features/weather/presentation/providers/weather_providers.dart';
import 'package:skycast/features/weather/presentation/widgets/current_weather_header.dart';
import 'package:skycast/features/weather/presentation/widgets/daily_forecast_list.dart';
import 'package:skycast/features/weather/presentation/widgets/details_grid.dart';
import 'package:skycast/features/weather/presentation/widgets/hourly_forecast_strip.dart';
import 'package:skycast/features/weather/presentation/widgets/loading_skeleton.dart';
import 'package:skycast/features/weather/presentation/widgets/status_banner.dart';
import 'package:skycast/features/weather/presentation/widgets/temperature_chart.dart';
import 'package:skycast/features/weather/presentation/widgets/weather_background.dart';
import 'package:skycast/features/weather/presentation/widgets/work_planner_card.dart';

/// One page of the home PageView: full weather for a single [city].
class CityWeatherPage extends ConsumerWidget {
  const CityWeatherPage({super.key, required this.city});

  final City city;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(airQualityProvider(city));
    try {
      ref.invalidate(forecastProvider(city));
      await ref.read(forecastProvider(city).future);
    } catch (_) {
      // The error is rendered by the AsyncValue below.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecast = ref.watch(forecastProvider(city));

    return forecast.when(
      data: (data) => WeatherBackground(
        condition: data.current.condition,
        isDay: data.current.isDay,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: _ForecastBody(city: city, forecast: data),
        ),
      ),
      loading: () => const WeatherBackground(child: WeatherLoadingSkeleton()),
      error: (error, _) => WeatherBackground(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: constraints.maxHeight,
                child: StateMessage(
                  onDark: true,
                  icon: error is NetworkFailure
                      ? Icons.wifi_off_rounded
                      : Icons.cloud_off_rounded,
                  title: 'Couldn\'t load weather for ${city.name}',
                  message: error is Failure
                      ? error.message
                      : 'Something went wrong. Please try again.',
                  actionLabel: 'Retry',
                  onAction: () => ref.invalidate(forecastProvider(city)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ForecastBody extends ConsumerWidget {
  const _ForecastBody({required this.city, required this.forecast});

  final City city;
  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    final unit = settings.temperatureUnit;
    final airQuality = ref.watch(airQualityProvider(city)).valueOrNull;
    final workWindow = ref.watch(workWindowProvider(forecast));
    final rainAlert = ref.watch(rainAlertProvider(forecast));
    final next24 = forecast.upcomingHours(24);
    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight;

    final header = CurrentWeatherHeader(
      city: city,
      forecast: forecast,
      unit: unit,
      rainAlert: rainAlert,
    );
    final status = StatusBanner(forecast: forecast);
    final planner = WorkPlannerCard(window: workWindow, unit: unit);
    final hourly = HourlyForecastStrip(hours: next24, unit: unit);
    final chart = TemperatureChart(hours: next24, unit: unit);
    final daily = DailyForecastList(
      days: forecast.daily,
      today: forecast.current.time,
      unit: unit,
    );
    final details = DetailsGrid(
      forecast: forecast,
      settings: settings,
      airQuality: airQuality,
    );

    const gap = SizedBox(height: 16);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 840;
        final padding = EdgeInsets.fromLTRB(16, topInset + 8, 16, 32);

        if (!wide) {
          // Phone: single column.
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            children: [
              header,
              gap,
              status,
              gap,
              planner,
              gap,
              hourly,
              gap,
              chart,
              gap,
              daily,
              gap,
              details,
            ],
          );
        }

        // Tablet / landscape: two columns.
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        header,
                        gap,
                        status,
                        gap,
                        planner,
                        gap,
                        hourly,
                        gap,
                        chart
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(children: [daily, gap, details]),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
