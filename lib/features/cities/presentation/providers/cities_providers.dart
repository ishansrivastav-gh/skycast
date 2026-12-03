import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skycast/core/network/dio_client.dart';
import 'package:skycast/core/storage/hive_boxes.dart';
import 'package:skycast/features/cities/data/datasources/cities_local_data_source.dart';
import 'package:skycast/features/cities/data/datasources/geocoding_remote_data_source.dart';
import 'package:skycast/features/cities/data/repositories/cities_repository_impl.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/cities/domain/entities/recent_searches.dart';
import 'package:skycast/features/cities/domain/repositories/cities_repository.dart';
import 'package:skycast/features/cities/domain/usecases/search_cities.dart';

// ---------------------------------------------------------------------------
// Dependency wiring (data -> domain)
// ---------------------------------------------------------------------------

final citiesRepositoryProvider = Provider<CitiesRepository>(
  (ref) => CitiesRepositoryImpl(
    remote: GeocodingRemoteDataSourceImpl(ref.watch(dioProvider)),
    local: CitiesLocalDataSourceImpl(ref.watch(prefsBoxProvider)),
  ),
);

final searchCitiesProvider = Provider<SearchCities>(
  (ref) => SearchCities(ref.watch(citiesRepositoryProvider)),
);

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

/// The (debounced) query typed in the search box.
final searchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

final searchResultsProvider =
    FutureProvider.autoDispose<List<City>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  return ref.watch(searchCitiesProvider)(query);
});

/// Cities the user pinned. Order = page order on the home screen.
class SavedCitiesNotifier extends Notifier<List<City>> {
  @override
  List<City> build() => ref.watch(citiesRepositoryProvider).savedCities();

  CitiesRepository get _repo => ref.read(citiesRepositoryProvider);

  /// Adds [city] if new. Returns its index in the list.
  Future<int> add(City city) async {
    final existing = state.indexOf(city);
    if (existing != -1) return existing;
    state = [...state, city];
    await _repo.saveCities(state);
    return state.length - 1;
  }

  Future<void> remove(City city) async {
    state = state.where((c) => c != city).toList();
    await _repo.saveCities(state);
  }

  Future<void> insertAt(int index, City city) async {
    final next = [...state]..insert(index.clamp(0, state.length), city);
    state = next;
    await _repo.saveCities(state);
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    final next = [...state];
    final city = next.removeAt(oldIndex);
    next.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, city);
    state = next;
    await _repo.saveCities(state);
  }
}

final savedCitiesProvider =
    NotifierProvider<SavedCitiesNotifier, List<City>>(SavedCitiesNotifier.new);

class RecentSearchesNotifier extends Notifier<RecentSearches> {
  @override
  RecentSearches build() =>
      RecentSearches(ref.watch(citiesRepositoryProvider).recentSearches());

  Future<void> _set(RecentSearches next) async {
    state = next;
    await ref.read(citiesRepositoryProvider).saveRecentSearches(next.items);
  }

  Future<void> add(City city) => _set(state.add(city));
  Future<void> remove(City city) => _set(state.remove(city));
  Future<void> clear() => _set(state.clear());
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, RecentSearches>(
  RecentSearchesNotifier.new,
);

/// Home PageView page the app should jump to (set after adding a city).
final selectedPageProvider = StateProvider<int>((ref) => 0);
