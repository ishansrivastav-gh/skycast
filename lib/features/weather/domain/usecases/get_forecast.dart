import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/weather/domain/entities/air_quality.dart';
import 'package:skycast/features/weather/domain/entities/weather_forecast.dart';
import 'package:skycast/features/weather/domain/repositories/weather_repository.dart';

class GetForecast {
  const GetForecast(this._repository);

  final WeatherRepository _repository;

  Future<WeatherForecast> call(City city) => _repository.getForecast(city);
}

class GetAirQuality {
  const GetAirQuality(this._repository);

  final WeatherRepository _repository;

  Future<AirQuality?> call(City city) => _repository.getAirQuality(city);
}
