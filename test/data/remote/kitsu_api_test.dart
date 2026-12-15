import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/data/remote/dio_factory.dart';
import 'package:anime_watchlist/data/remote/kitsu_api.dart';
import 'package:anime_watchlist/data/remote/safe_call.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';

/// Builds a [KitsuApi] whose requests are answered by [handler].
(KitsuApi, FakeHttpAdapter) buildApi(
  (int, Object?) Function(RequestOptions options) handler,
) {
  final adapter = FakeHttpAdapter(handler);
  final dio = createKitsuDio()..httpClientAdapter = adapter;
  return (KitsuApi(dio), adapter);
}

void main() {
  group('KitsuApi', () {
    test('getSeason filters by season and year, most popular first',
        () async {
      final (api, adapter) =
          buildApi((_) => (200, readJsonFixture('season_fall_2026.json')));

      final result = await api.getSeason('fall', 2026);

      expect(result.data, hasLength(2));
      final request = adapter.requests.single;
      expect(request.uri.host, 'kitsu.io');
      expect(request.uri.path, '/api/edge/anime');
      expect(request.uri.queryParameters, {
        'filter[season]': 'fall',
        'filter[seasonYear]': '2026',
        'sort': '-userCount',
        'page[limit]': '20',
      });
    });

    test('searchAnime sends the text as filter[text]', () async {
      final (api, adapter) =
          buildApi((_) => (200, readJsonFixture('season_fall_2026.json')));

      await api.searchAnime('frieren');

      final request = adapter.requests.single;
      expect(request.uri.path, '/api/edge/anime');
      expect(request.uri.queryParameters['filter[text]'], 'frieren');
    });

    test('getAnime puts the id in the path', () async {
      final (api, adapter) =
          buildApi((_) => (200, readJsonFixture('anime_detail.json')));

      final result = await api.getAnime(46474);

      expect(result.data.id, 46474);
      expect(adapter.requests.single.uri.path, '/api/edge/anime/46474');
    });
  });

  group('seasonAt', () {
    test('maps months to Kitsu seasons', () {
      expect(seasonAt(DateTime(2026, 1, 15)), (season: 'winter', year: 2026));
      expect(seasonAt(DateTime(2026, 3, 31)), (season: 'winter', year: 2026));
      expect(seasonAt(DateTime(2026, 4, 1)), (season: 'spring', year: 2026));
      expect(seasonAt(DateTime(2026, 8, 10)), (season: 'summer', year: 2026));
      expect(seasonAt(DateTime(2026, 12, 15)), (season: 'fall', year: 2026));
    });
  });

  group('safeCall', () {
    test('maps HTTP 429 to RateLimitedException', () async {
      final (api, _) = buildApi((_) => (429, {'status': 429}));

      await expectLater(
        safeCall(() => api.getAnime(1)),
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
        safeCall(() => api.getAnime(1)),
        throwsA(isA<NetworkException>()),
      );
    });

    test('maps a malformed body to ParseException', () async {
      final (api, _) = buildApi((_) => (200, {'data': 'not a list'}));

      await expectLater(
        safeCall(() => api.getAnime(1)),
        throwsA(isA<ParseException>()),
      );
    });

    test('returns the value when the call succeeds', () async {
      final value = await safeCall(() async => 42);
      expect(value, 42);
    });
  });
}
