import 'package:skycast/features/cities/domain/entities/city.dart';

abstract class CitiesRepository {
  /// Throws a `Failure` on network/server errors.
  Future<List<City>> search(String query);

  List<City> savedCities();
  Future<void> saveCities(List<City> cities);

  List<City> recentSearches();
  Future<void> saveRecentSearches(List<City> cities);
}
