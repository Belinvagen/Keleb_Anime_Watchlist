import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/data/remote/safe_call.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _dio(DioExceptionType type, {int? status, Object? error}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type,
    error: error,
    response: status == null
        ? null
        : Response(requestOptions: options, statusCode: status),
  );
}

void main() {
  test('returns the value when the call succeeds', () async {
    expect(await safeCall(() async => 42), 42);
  });

  test('a FormatException or TypeError becomes ParseException', () async {
    await expectLater(
      safeCall<void>(() async => throw const FormatException('bad')),
      throwsA(isA<ParseException>()),
    );
    await expectLater(
      // A wrong JSON type in generated fromJson code throws a TypeError.
      safeCall<int>(() async => (<String, dynamic>{'a': 'x'}['a']) as int),
      throwsA(isA<ParseException>()),
    );
  });

  group('mapDioException', () {
    test('timeouts and connection errors are network problems', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(mapDioException(_dio(type)), isA<NetworkException>());
      }
    });

    test('HTTP status codes', () {
      expect(
        mapDioException(_dio(DioExceptionType.badResponse, status: 429)),
        isA<RateLimitedException>(),
      );
      final notFound =
          mapDioException(_dio(DioExceptionType.badResponse, status: 404));
      expect((notFound as ServerException).statusCode, 404);
      expect(notFound.message, 'Not found.');
      expect(
        mapDioException(_dio(DioExceptionType.badResponse, status: 503))
            .message,
        'Server error (503). Please try again later.',
      );
    });

    test('unknown errors: parse problem or network', () {
      expect(
        mapDioException(
          _dio(DioExceptionType.unknown, error: const FormatException()),
        ),
        isA<ParseException>(),
      );
      expect(
        mapDioException(_dio(DioExceptionType.unknown)),
        isA<NetworkException>(),
      );
    });
  });
}
