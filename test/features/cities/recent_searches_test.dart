import 'package:flutter_test/flutter_test.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/cities/domain/entities/recent_searches.dart';

City city(int id) => City(
      id: id,
      name: 'City $id',
      latitude: id.toDouble(),
      longitude: id.toDouble(),
    );

void main() {
  test('newest search goes to the front', () {
    final r = const RecentSearches().add(city(1)).add(city(2));
    expect(r.items, [city(2), city(1)]);
  });

  test('re-adding moves the city to the front without duplicates', () {
    final r = const RecentSearches().add(city(1)).add(city(2)).add(city(1));
    expect(r.items, [city(1), city(2)]);
  });

  test('evicts the least recently used city when full', () {
    var r = const RecentSearches([], 3);
    for (var i = 1; i <= 4; i++) {
      r = r.add(city(i));
    }
    expect(r.items, [city(4), city(3), city(2)]);
  });

  test('remove and clear', () {
    final r = const RecentSearches().add(city(1)).add(city(2));
    expect(r.remove(city(1)).items, [city(2)]);
    expect(r.clear().items, isEmpty);
  });
}
