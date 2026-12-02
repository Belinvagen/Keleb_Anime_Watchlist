import 'package:anime_watchlist/data/remote/dto/responses.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('parses a single anime response into AnimeDto', () {
    final response = AnimeResponse.fromJson(
      readJsonFixture('anime_detail.json'),
    );
    final anime = response.data;

    expect(anime.malId, 52991);
    expect(anime.title, 'Sousou no Frieren');
    expect(anime.titleEnglish, "Frieren: Beyond Journey's End");
    expect(anime.type, 'TV');
    expect(anime.episodes, 28);
    expect(anime.status, 'Finished Airing');
    expect(anime.airing, isFalse);
    expect(anime.score, 9.3);
    expect(anime.year, 2023);
    expect(anime.synopsis, startsWith('An elf mage'));
    expect(
      anime.imageUrl,
      'https://cdn.myanimelist.net/images/anime/1015/138006l.jpg',
    );
  });

  test('parses a list response with pagination and null fields', () {
    final response = AnimeListResponse.fromJson(
      readJsonFixture('season_now.json'),
    );

    expect(response.data, hasLength(2));
    expect(response.pagination?.hasNextPage, isTrue);
    expect(response.pagination?.lastVisiblePage, 4);

    // An integer score in JSON still becomes a double.
    expect(response.data.first.score, 9.0);

    final upcoming = response.data.last;
    expect(upcoming.malId, 99999);
    expect(upcoming.titleEnglish, isNull);
    expect(upcoming.episodes, isNull);
    expect(upcoming.score, isNull);
    expect(upcoming.imageUrl, isNull);
  });
}
