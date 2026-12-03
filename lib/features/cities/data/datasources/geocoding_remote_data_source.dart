import 'package:dio/dio.dart';
import 'package:skycast/core/network/api_endpoints.dart';
import 'package:skycast/core/network/dio_client.dart';
import 'package:skycast/features/cities/data/models/city_model.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';

abstract class GeocodingRemoteDataSource {
  Future<List<City>> search(String query);
}

class GeocodingRemoteDataSourceImpl implements GeocodingRemoteDataSource {
  GeocodingRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<City>> search(String query) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.geocoding,
        queryParameters: {
          'name': query,
          'count': 10,
          'language': 'en',
          'format': 'json',
        },
      );
      // The API omits "results" entirely when nothing matches.
      final results = response.data?['results'] as List?;
      if (results == null) return const [];
      return results
          .cast<Map<String, dynamic>>()
          .map(CityModel.fromGeocoding)
          .toList();
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
