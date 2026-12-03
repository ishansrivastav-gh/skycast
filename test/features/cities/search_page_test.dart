import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:skycast/core/errors/failure.dart';
import 'package:skycast/core/storage/hive_boxes.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/cities/domain/repositories/cities_repository.dart';
import 'package:skycast/features/cities/presentation/pages/search_page.dart';
import 'package:skycast/features/cities/presentation/providers/cities_providers.dart';

class FakeCitiesRepository implements CitiesRepository {
  FakeCitiesRepository({this.fail = false});

  final bool fail;
  final List<String> queries = [];
  List<City> _saved = [];
  List<City> _recent = [];

  @override
  Future<List<City>> search(String query) async {
    queries.add(query);
    if (fail) throw const NetworkFailure('You are offline.');
    return const [
      City(
        id: 1,
        name: 'Chennai',
        latitude: 13.08,
        longitude: 80.27,
        region: 'Tamil Nadu',
        country: 'India',
      ),
    ];
  }

  @override
  List<City> savedCities() => _saved;

  @override
  Future<void> saveCities(List<City> cities) async => _saved = cities;

  @override
  List<City> recentSearches() => _recent;

  @override
  Future<void> saveRecentSearches(List<City> cities) async => _recent = cities;
}

void main() {
  late Box<String> prefs;

  setUpAll(() async {
    Hive.init(Directory.systemTemp.createTempSync('skycast_test').path);
    prefs = await Hive.openBox<String>('prefs_test');
  });

  tearDownAll(() => Hive.close());

  Widget app(FakeCitiesRepository repo) => ProviderScope(
        overrides: [
          prefsBoxProvider.overrideWithValue(prefs),
          citiesRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(home: SearchPage()),
      );

  testWidgets('debounces typing and shows results', (tester) async {
    final repo = FakeCitiesRepository();
    await tester.pumpWidget(app(repo));

    await tester.enterText(find.byKey(const Key('search_field')), 'Ch');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byKey(const Key('search_field')), 'Chen');

    // Nothing sent while the user is still typing.
    expect(repo.queries, isEmpty);

    await tester.pump(const Duration(milliseconds: 500)); // debounce fires
    await tester.pump(); // future resolves

    expect(repo.queries, ['Chen']); // one API call, not one per keystroke
    expect(find.text('Chennai'), findsOneWidget);
    expect(find.text('Tamil Nadu, India'), findsOneWidget);
  });

  testWidgets('shows an error state with Retry when offline', (tester) async {
    await tester.pumpWidget(app(FakeCitiesRepository(fail: true)));

    await tester.enterText(find.byKey(const Key('search_field')), 'Delhi');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    expect(find.text('Search failed'), findsOneWidget);
    expect(find.text('You are offline.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
