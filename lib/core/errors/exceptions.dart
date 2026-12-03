/// Low-level exceptions thrown by data sources. They never reach the UI:
/// repositories translate them into `Failure`s.
class NetworkException implements Exception {
  const NetworkException([this.message = 'Network unavailable']);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

class ServerException implements Exception {
  const ServerException({this.statusCode, this.message = 'Server error'});

  final int? statusCode;
  final String message;

  @override
  String toString() => 'ServerException($statusCode): $message';
}
