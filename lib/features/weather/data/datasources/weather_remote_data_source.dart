import 'package:dio/dio.dart';
import 'package:skycast/core/errors/exceptions.dart';
import 'package:skycast/core/network/api_endpoints.dart';
import 'package:skycast/core/network/dio_client.dart';
import 'package:skycast/features/weather/data/models/weather_forecast_model.dart';

/// Talks to the Open-Meteo REST API. Returns raw JSON so the repository can
/// cache exactly what the server sent.
abstract class WeatherRemoteDataSource {
  Future<Map<String, dynamic>> fetchForecast(double latitude, double longitude);

  Future<Map<String, dynamic>> fetchAirQuality(
    double latitude,
    double longitude,
  );
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  WeatherRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> fetchForecast(
    double latitude,
    double longitude,
  ) {
    return _get(
      ApiEndpoints.forecast,
      WeatherForecastModel.queryFor(latitude, longitude),
    );
  }

  @override
  Future<Map<String, dynamic>> fetchAirQuality(
    double latitude,
    double longitude,
  ) {
    return _get(ApiEndpoints.airQuality, {
      'latitude': latitude,
      'longitude': longitude,
      'current': 'us_aqi,pm2_5',
    });
  }

  Future<Map<String, dynamic>> _get(
    String url,
    Map<String, dynamic> query,
  ) async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>(url, queryParameters: query);
      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response');
      }
      return data;
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
