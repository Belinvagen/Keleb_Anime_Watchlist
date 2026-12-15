import 'package:dio/dio.dart';

import 'app_exception.dart';

/// Runs an API [call] and converts any failure into an [AppException].
///
/// ```dart
/// final page = await safeCall(() => api.getAnime(46474));
/// ```
Future<T> safeCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    throw mapDioException(e);
  } on FormatException {
    throw const ParseException();
  } on TypeError {
    // Generated fromJson code throws TypeError when a field has the wrong type.
    throw const ParseException();
  }
}

/// Maps a [DioException] to the matching [AppException] subtype.
AppException mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.badResponse:
      final status = e.response?.statusCode;
      if (status == 429) return const RateLimitedException();
      if (status == 404) return const ServerException(404, 'Not found.');
      return ServerException(status);
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      final cause = e.error;
      if (cause is FormatException || cause is TypeError) {
        return const ParseException();
      }
      // SocketException and friends end up here on some platforms.
      return const NetworkException();
  }
}
