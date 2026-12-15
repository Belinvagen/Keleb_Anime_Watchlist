import 'package:anime_watchlist/data/local/app_database.dart';
import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/data/repository/anime_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_kitsu_api.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeKitsuApi api;
  late AnimeRepository repository;

  setUp(() {
    db = createTestDatabase();
    api = FakeKitsuApi();
    repository = AnimeRepository(
      api: api,
      dao: db.animeDao,
      clock: () => DateTime(2026, 12, 5, 12),
    );
  });
  tearDown(() => db.close());

  List<int> ids(List<dynamic> anime) => [for (final a in anime) a.id as int];

  test('refreshDiscover writes rows and the stream emits them', () async {
    api.seasonNow = [dto(3), dto(1), dto(2)];

    final expectation = expectLater(
      repository.watchDiscover().map(ids),
      emitsInOrder([
        isEmpty,
        [3, 1, 2],
      ]),
    );

    await pumpEventQueue();
    await repository.refreshDiscover();

    await expectation;
  });

  test('refreshDiscover asks Kitsu for the season of today', () async {
    // The clock says 5 Dec 2026: the fall season.
    await repository.refreshDiscover();

    expect(api.calls, ['season:fall-2026']);
  });

  test('adult titles never reach the database', () async {
    api.seasonNow = [dto(1), dto(2, nsfw: true)];

    await repository.refreshDiscover();

    expect(ids(await repository.watchDiscover().first), [1]);
  });

  test('refreshDiscover replaces the feed but keeps old rows cached', () async {
    api.seasonNow = [dto(1), dto(2)];
    await repository.refreshDiscover();

    api.seasonNow = [dto(2), dto(3)];
    await repository.refreshDiscover();

    expect(ids(await repository.watchDiscover().first), [2, 3]);
    // Anime 1 left the feed but is still available offline.
    expect(await repository.watchAnime(1).first, isNotNull);
  });

  test('an API failure leaves cached rows untouched and throws AppException',
      () async {
    api.seasonNow = [dto(1), dto(2)];
    await repository.refreshDiscover();

    api.error = rateLimitError();

    await expectLater(
      repository.refreshDiscover(),
      throwsA(isA<RateLimitedException>()),
    );
    expect(ids(await repository.watchDiscover().first), [1, 2]);
  });

  test('duplicate anime in one response are stored once', () async {
    api.seasonNow = [dto(1), dto(2), dto(1)];

    await repository.refreshDiscover();

    expect(ids(await repository.watchDiscover().first), [1, 2]);
  });

  test('refreshAnime updates details and keeps the feed position', () async {
    api.seasonNow = [dto(1), dto(2, episodes: null)];
    await repository.refreshDiscover();

    api.byId[2] = dto(2, title: 'Two', episodes: 24);
    await repository.refreshAnime(2);

    final anime = await repository.watchAnime(2).first;
    expect(anime!.title, 'Two');
    expect(anime.episodes, 24);
    expect(ids(await repository.watchDiscover().first), [1, 2]);
  });

  test('refreshAnime maps a missing anime to ServerException 404', () async {
    await expectLater(
      repository.refreshAnime(404),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 404),
      ),
    );
  });

  test('search returns results and caches them outside the feed', () async {
    api.searchResults = [dto(10, title: 'Frieren'), dto(11)];

    final results = await repository.search('frieren');

    expect(ids(results), [10, 11]);
    expect(results.first.title, 'Frieren');
    expect(api.calls, ['search:frieren']);
    expect(await repository.watchAnime(10).first, isNotNull);
    expect(await repository.watchDiscover().first, isEmpty);
  });
}
