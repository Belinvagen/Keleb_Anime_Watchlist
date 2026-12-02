/// Every failure the data layer can report. Screens switch over these
/// subtypes to show a readable message; they never see a `DioException`.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// Short, user-facing description.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, DNS failure or timeout.
final class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection.']);
}

/// HTTP 429: Jikan allows about 3 requests per second and 60 per minute.
final class RateLimitedException extends AppException {
  const RateLimitedException([
    super.message = 'Too many requests. Please wait a moment and try again.',
  ]);
}

/// Any other non-2xx response.
final class ServerException extends AppException {
  const ServerException(this.statusCode, [String? message])
      : super(message ?? 'Server error ($statusCode). Please try again later.');

  final int? statusCode;
}

/// The response arrived but did not match the expected JSON shape.
final class ParseException extends AppException {
  const ParseException([super.message = 'Received unexpected data.']);
}
