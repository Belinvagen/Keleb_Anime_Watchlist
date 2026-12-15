import 'package:anime_watchlist/data/remote/dto/anime_dto.dart';
import 'package:anime_watchlist/data/remote/dto/responses.dart';
import 'package:anime_watchlist/data/remote/kitsu_api.dart';
import 'package:dio/dio.dart';

/// Hand-written [KitsuApi] for tests: returns whatever is in the public
/// fields, or throws [error] if it is set. Records every call.
class FakeKitsuApi implements KitsuApi {
  /// What [getSeason] returns, whatever season is asked for.
  List<AnimeDto> seasonNow = [];
  List<AnimeDto> searchResults = [];
  Map<int, AnimeDto> byId = {};

  /// When set, every call throws this instead of answering.
  Object? error;

  /// e.g. `season:fall-2026`, `search:frieren`, `anime:46474`.
  final List<String> calls = [];

  Future<T> _answer<T>(String call, T Function() value) async {
    calls.add(call);
    final e = error;
    if (e != null) throw e;
    return value();
  }

  @override
  Future<AnimeListResponse> getSeason(
    String season,
    int year, {
    String sort = '-userCount',
    int limit = kitsuPageLimit,
  }) =>
      _answer('season:$season-$year', () => AnimeListResponse(data: seasonNow));

  @override
  Future<AnimeListResponse> searchAnime(
    String query, {
    int limit = kitsuPageLimit,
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

/// A Kitsu DTO with sensible defaults for tests. [status] is Kitsu's raw
/// value (`current`, `finished`, `upcoming`); the app shows it as
/// "Currently Airing" and so on.
AnimeDto dto(
  int id, {
  String? title,
  int? episodes = 12,
  String status = 'current',
  bool nsfw = false,
}) {
  return AnimeDto(
    id: id,
    attributes: AnimeAttributesDto(
      canonicalTitle: title ?? 'Anime $id',
      subtype: 'TV',
      episodeCount: episodes,
      status: status,
      nsfw: nsfw,
    ),
  );
}

/// The error Dio throws for an HTTP 429 response.
DioException rateLimitError() {
  final options = RequestOptions(path: '/anime');
  return DioException.badResponse(
    statusCode: 429,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: 429),
  );
}
