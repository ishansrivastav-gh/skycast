/// Open-Meteo endpoints. Free, no API key required, so there are no secrets
/// in this repository and the app runs right after cloning.
class ApiEndpoints {
  ApiEndpoints._();

  static const String forecast = 'https://api.open-meteo.com/v1/forecast';
  static const String geocoding =
      'https://geocoding-api.open-meteo.com/v1/search';
  static const String airQuality =
      'https://air-quality-api.open-meteo.com/v1/air-quality';
}
