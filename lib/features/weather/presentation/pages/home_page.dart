import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skycast/core/router/app_router.dart';
import 'package:skycast/core/widgets/state_message.dart';
import 'package:skycast/features/cities/presentation/providers/cities_providers.dart';
import 'package:skycast/features/location/presentation/location_weather_page.dart';
import 'package:skycast/features/settings/presentation/settings_providers.dart';
import 'package:skycast/features/weather/presentation/pages/city_weather_page.dart';
import 'package:skycast/features/weather/presentation/widgets/weather_background.dart';

/// Swipeable pages: [My location] + saved cities.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _jumpTo(int page) {
    if (!_controller.hasClients) return;
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final useLocation =
        ref.watch(settingsProvider.select((s) => s.useDeviceLocation));
    final cities = ref.watch(savedCitiesProvider);
    final pageCount = cities.length + (useLocation ? 1 : 0);

    // Jump after a city is picked in search.
    ref.listen<int>(selectedPageProvider, (_, next) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpTo(next));
    });

    // Keep the current index valid when pages are removed.
    if (pageCount > 0 && _page >= pageCount) {
      _page = pageCount - 1;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: pageCount > 1
            ? _PageDots(
                count: pageCount, index: _page, hasLocation: useLocation)
            : const Text('SkyCast'),
        actions: [
          IconButton(
            tooltip: 'Add city',
            icon: const Icon(Icons.add_location_alt_outlined),
            onPressed: () => context.push(AppRoutes.search),
          ),
          IconButton(
            tooltip: 'Manage cities',
            icon: const Icon(Icons.format_list_bulleted_rounded),
            onPressed: () => context.push(AppRoutes.cities),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: pageCount == 0
          ? WeatherBackground(
              child: StateMessage(
                onDark: true,
                icon: Icons.travel_explore_rounded,
                title: 'Welcome to SkyCast',
                message:
                    'Add a city or use your location to see the forecast and '
                    'your best hours to work outdoors.',
                actionLabel: 'Use my location',
                onAction: () => ref
                    .read(settingsProvider.notifier)
                    .setUseDeviceLocation(true),
                secondaryActionLabel: 'Search for a city',
                onSecondaryAction: () => context.push(AppRoutes.search),
              ),
            )
          : PageView.builder(
              controller: _controller,
              itemCount: pageCount,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) {
                if (useLocation && i == 0) return const LocationWeatherPage();
                final city = cities[i - (useLocation ? 1 : 0)];
                return CityWeatherPage(key: ValueKey(city), city: city);
              },
            ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({
    required this.count,
    required this.index,
    required this.hasLocation,
  });

  final int count;
  final int index;
  final bool hasLocation;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: hasLocation && i == 0
                ? Icon(
                    Icons.near_me_rounded,
                    size: 12,
                    color: i == index ? Colors.white : Colors.white54,
                  )
                : AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: i == index ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i == index ? Colors.white : Colors.white54,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
          ),
      ],
    );
  }
}
