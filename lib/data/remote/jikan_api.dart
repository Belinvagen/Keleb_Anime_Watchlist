import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'dto/responses.dart';

part 'jikan_api.g.dart';

const String jikanBaseUrl = 'https://api.jikan.moe/v4';

/// Typed client for the Jikan v4 REST API. The implementation is generated
/// by retrofit_generator into `jikan_api.g.dart`.
///
/// Wrap calls in `safeCall` so failures surface as an `AppException`.
@RestApi(baseUrl: jikanBaseUrl)
abstract class JikanApi {
  factory JikanApi(Dio dio, {String? baseUrl}) = _JikanApi;

  /// Anime airing this season (the Discover feed).
  @GET('/seasons/now')
  Future<AnimeListResponse> getSeasonNow({
    @Query('page') int? page,
    @Query('sfw') bool? sfw = true,
  });

  /// Top-ranked anime.
  @GET('/top/anime')
  Future<AnimeListResponse> getTopAnime({
    @Query('page') int? page,
    @Query('sfw') bool? sfw = true,
  });

  /// Catalog search by title.
  @GET('/anime')
  Future<AnimeListResponse> searchAnime(
    @Query('q') String query, {
    @Query('page') int? page,
    @Query('sfw') bool? sfw = true,
  });

  /// Full details for one anime.
  @GET('/anime/{id}')
  Future<AnimeResponse> getAnime(@Path('id') int id);
}
