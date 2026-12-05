import 'package:anime_watchlist/data/remote/dto/anime_dto.dart';
import 'package:anime_watchlist/data/remote/dto/responses.dart';
import 'package:anime_watchlist/data/remote/jikan_api.dart';
import 'package:dio/dio.dart';

/// Hand-written [JikanApi] for tests: returns whatever is in the public
/// fields, or throws [error] if it is set. Records every call.
class FakeJikanApi implements JikanApi {
  List<AnimeDto> seasonNow = [];
  List<AnimeDto> searchResults = [];
  Map<int, AnimeDto> byId = {};

  /// When set, every call throws this instead of answering.
  Object? error;

  final List<String> calls = [];

  Future<T> _answer<T>(String call, T Function() value) async {
    calls.add(call);
    final e = error;
    if (e != null) throw e;
    return value();
  }

  @override
  Future<AnimeListResponse> getSeasonNow({int? page, bool? sfw = true}) =>
      _answer('seasonNow', () => AnimeListResponse(data: seasonNow));

  @override
  Future<AnimeListResponse> getTopAnime({int? page, bool? sfw = true}) =>
      _answer('top', () => AnimeListResponse(data: seasonNow));

  @override
  Future<AnimeListResponse> searchAnime(
    String query, {
    int? page,
    bool? sfw = true,
  }) =>
      _answer('search:$query', () => AnimeListResponse(data: searchResults));

  @override
  Future<AnimeResponse> getAnime(int id) => _answer(
        'anime:$id',
        () => AnimeResponse(
          data: byId[id] ??
              (throw DioException.badResponse(
                statusCode: 404,
                requestOptions: RequestOptions(path: '/anime/$id'),
                response: Response(
                  requestOptions: RequestOptions(path: '/anime/$id'),
                  statusCode: 404,
                ),
              )),
        ),
      );
}

/// A DTO with sensible defaults for tests.
AnimeDto dto(int id, {String? title, int? episodes = 12, String? status}) {
  return AnimeDto(
    malId: id,
    title: title ?? 'Anime $id',
    episodes: episodes,
    status: status ?? 'Currently Airing',
  );
}

/// The error Dio throws for an HTTP 429 response.
DioException rateLimitError() {
  final options = RequestOptions(path: '/seasons/now');
  return DioException.badResponse(
    statusCode: 429,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: 429),
  );
}
