import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skycast/features/cities/presentation/pages/manage_cities_page.dart';
import 'package:skycast/features/cities/presentation/pages/search_page.dart';
import 'package:skycast/features/settings/presentation/settings_page.dart';
import 'package:skycast/features/weather/presentation/pages/home_page.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String search = '/search';
  static const String cities = '/cities';
  static const String settings = '/settings';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(path: AppRoutes.home, builder: (_, __) => const HomePage()),
      GoRoute(path: AppRoutes.search, builder: (_, __) => const SearchPage()),
      GoRoute(
        path: AppRoutes.cities,
        builder: (_, __) => const ManageCitiesPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsPage(),
      ),
    ],
  );
});
