import 'package:skycast/core/errors/exceptions.dart';
import 'package:skycast/core/errors/failure.dart';
import 'package:skycast/features/cities/data/datasources/cities_local_data_source.dart';
import 'package:skycast/features/cities/data/datasources/geocoding_remote_data_source.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/cities/domain/repositories/cities_repository.dart';

class CitiesRepositoryImpl implements CitiesRepository {
  CitiesRepositoryImpl({
    required GeocodingRemoteDataSource remote,
    required CitiesLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final GeocodingRemoteDataSource _remote;
  final CitiesLocalDataSource _local;

  @override
  Future<List<City>> search(String query) async {
    try {
      return await _remote.search(query);
    } on NetworkException {
      throw const NetworkFailure(
        'You are offline. Search needs an internet connection.',
      );
    } on ServerException {
      throw const ServerFailure('Search is unavailable right now.');
    }
  }

  @override
  List<City> savedCities() => _local.readSaved();

  @override
  Future<void> saveCities(List<City> cities) async {
    try {
      await _local.writeSaved(cities);
    } catch (_) {
      throw const CacheFailure('Could not save your cities.');
    }
  }

  @override
  List<City> recentSearches() => _local.readRecent();

  @override
  Future<void> saveRecentSearches(List<City> cities) =>
      _local.writeRecent(cities);
}
