import 'package:anime_watchlist/data/remote/dto/responses.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  // Both fixtures are real Kitsu responses, trimmed to the fields we read.

  test('parses a single anime response and converts Kitsu values', () {
    final anime =
        AnimeResponse.fromJson(readJsonFixture('anime_detail.json')).data;

    expect(anime.id, 46474); // Kitsu sends "46474" as a string
    expect(anime.title, 'Sousou no Frieren');
    expect(anime.titleEnglish, 'Frieren: Beyond Journey’s End');
    expect(anime.type, 'TV');
    expect(anime.episodes, 28);
    expect(anime.status, 'Finished Airing'); // from "finished"
    expect(anime.score, 8.89); // from "88.87" out of 100
    expect(anime.year, 2023); // from "2023-09-29"
    expect(anime.synopsis, startsWith('After the party of heroes'));
    expect(anime.imageUrl, contains('/anime/46474/poster_image/large-'));
    expect(anime.isAdult, isFalse);
  });

  test('parses a list response; unknown values stay null', () {
    final response =
        AnimeListResponse.fromJson(readJsonFixture('season_fall_2026.json'));

    expect(response.data, hasLength(2));
    final airing = response.data.first;
    expect(airing.id, 46917);
    expect(airing.status, 'Currently Airing'); // from "current"
    expect(airing.year, 2026);

    final unknown = response.data.last;
    expect(unknown.id, 48397);
    expect(unknown.episodes, isNull);
    expect(unknown.score, isNull);
  });

  test('type and status labels', () {
    AnimeResponse parse(Map<String, dynamic> attributes) =>
        AnimeResponse.fromJson({
          'data': {'id': '1', 'type': 'anime', 'attributes': attributes},
        });

    expect(parse({'subtype': 'movie'}).data.type, 'Movie');
    expect(parse({'subtype': 'special'}).data.type, 'Special');
    expect(parse({'status': 'upcoming'}).data.status, 'Not yet aired');
    expect(parse({'status': 'tba'}).data.status, 'Not yet aired');
    // A number instead of a string still works.
    expect(parse({'averageRating': 75}).data.score, 7.5);
    // No English title: falls back to null (the app shows the romanized one).
    expect(
        parse({
          'titles': {'en': ''}
        }).data.titleEnglish,
        isNull);
    expect(parse({'nsfw': true}).data.isAdult, isTrue);
  });

  test(
      'a malformed id is a FormatException (safeCall turns it into '
      'ParseException)', () {
    expect(
      () => AnimeResponse.fromJson({
        'data': {'id': 'abc', 'type': 'anime', 'attributes': {}},
      }),
      throwsFormatException,
    );
  });
}
