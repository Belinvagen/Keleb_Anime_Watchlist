import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/data/remote/dio_factory.dart';
import 'package:anime_watchlist/data/remote/jikan_api.dart';
import 'package:anime_watchlist/data/remote/safe_call.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';

/// Builds a [JikanApi] whose requests are answered by [handler].
(JikanApi, FakeHttpAdapter) buildApi(
  (int, Object?) Function(RequestOptions options) handler,
) {
  final adapter = FakeHttpAdapter(handler);
  final dio = createJikanDio()..httpClientAdapter = adapter;
  return (JikanApi(dio), adapter);
}

void main() {
  group('JikanApi', () {
    test('getSeasonNow calls /seasons/now and parses the list', () async {
      final (api, adapter) =
          buildApi((_) => (200, readJsonFixture('season_now.json')));

      final result = await api.getSeasonNow(page: 2);

      expect(result.data, hasLength(2));
      final request = adapter.requests.single;
      expect(request.uri.host, 'api.jikan.moe');
      expect(request.uri.path, '/v4/seasons/now');
      expect(request.uri.queryParameters, {'page': '2', 'sfw': 'true'});
    });

    test('searchAnime sends the query as q', () async {
      final (api, adapter) =
          buildApi((_) => (200, readJsonFixture('season_now.json')));

      await api.searchAnime('frieren');

      final request = adapter.requests.single;
      expect(request.uri.path, '/v4/anime');
      expect(request.uri.queryParameters['q'], 'frieren');
    });

    test('getAnime puts the id in the path', () async {
      final (api, adapter) =
          buildApi((_) => (200, readJsonFixture('anime_detail.json')));

      final result = await api.getAnime(52991);

      expect(result.data.malId, 52991);
      expect(adapter.requests.single.uri.path, '/v4/anime/52991');
    });
  });

  group('safeCall', () {
    test('maps HTTP 429 to RateLimitedException', () async {
      final (api, _) = buildApi((_) => (429, {'status': 429}));

      await expectLater(
        safeCall(() => api.getSeasonNow()),
        throwsA(isA<RateLimitedException>()),
      );
    });

    test('maps HTTP 500 to ServerException with the status code', () async {
      final (api, _) = buildApi((_) => (500, {'status': 500}));

      await expectLater(
        safeCall(() => api.getAnime(1)),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 500),
        ),
      );
    });

    test('maps a connection error to NetworkException', () async {
      final (api, _) = buildApi(
        (options) => throw DioException.connectionError(
          requestOptions: options,
          reason: 'offline',
        ),
      );

      await expectLater(
        safeCall(() => api.getSeasonNow()),
        throwsA(isA<NetworkException>()),
      );
    });

    test('maps a malformed body to ParseException', () async {
      final (api, _) = buildApi((_) => (200, {'data': 'not a list'}));

      await expectLater(
        safeCall(() => api.getSeasonNow()),
        throwsA(isA<ParseException>()),
      );
    });

    test('returns the value when the call succeeds', () async {
      final value = await safeCall(() async => 42);
      expect(value, 42);
    });
  });
}
