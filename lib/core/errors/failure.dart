/// A user-presentable error. Repositories convert low-level exceptions
/// (Dio, Hive, Geolocator...) into a [Failure] so the UI never sees raw errors.
sealed class Failure implements Exception {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// No internet / timeout and nothing cached to fall back to.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Check your network and try again.',
  ]);
}

/// The API answered with an error or unexpected data.
class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'The weather service is not responding. Please try again.',
  ]);
}

/// Reading / writing local storage failed.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read saved data.']);
}

enum LocationFailureReason { serviceDisabled, denied, deniedForever, timeout }

/// Location could not be determined. [reason] lets the UI offer the right
/// fix (open location settings vs. app settings vs. retry).
class LocationFailure extends Failure {
  const LocationFailure(this.reason, super.message);

  final LocationFailureReason reason;
}
