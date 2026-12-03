import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/cities/domain/repositories/cities_repository.dart';

class SearchCities {
  const SearchCities(this._repository, {this.minLength = 2});

  final CitiesRepository _repository;

  /// Avoids pointless API calls for 0-1 characters.
  final int minLength;

  Future<List<City>> call(String query) async {
    final q = query.trim();
    if (q.length < minLength) return const [];
    return _repository.search(q);
  }
}
