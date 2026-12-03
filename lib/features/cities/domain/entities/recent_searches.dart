import 'package:skycast/features/cities/domain/entities/city.dart';

/// Fixed-size most-recently-used list (LRU eviction).
///
/// - Adding an existing city moves it to the front (no duplicates).
/// - When full, the least recently used city (the last one) is dropped.
///
/// Immutable: every operation returns a new instance, which plays nicely
/// with Riverpod state.
class RecentSearches {
  const RecentSearches([this.items = const [], this.capacity = 5]);

  final List<City> items;
  final int capacity;

  RecentSearches add(City city) {
    final next = [
      city,
      ...items.where((c) => c != city),
    ];
    return RecentSearches(
      next.length > capacity ? next.sublist(0, capacity) : next,
      capacity,
    );
  }

  RecentSearches remove(City city) =>
      RecentSearches(items.where((c) => c != city).toList(), capacity);

  RecentSearches clear() => RecentSearches(const [], capacity);
}
