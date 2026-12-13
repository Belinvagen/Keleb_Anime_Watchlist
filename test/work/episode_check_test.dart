import 'package:anime_watchlist/data/local/app_database.dart';
import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/data/repository/anime_repository.dart';
import 'package:anime_watchlist/data/repository/entries_repository.dart';
import 'package:anime_watchlist/work/episode_changes.dart';
import 'package:anime_watchlist/work/episode_check.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_jikan_api.dart';
import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeJikanApi api;
  late AnimeRepository anime;
  late EntriesRepository entries;
  late List<EpisodeChange> notified;
  late List<Duration> delays;
  late EpisodeCheck check;

  setUp(() async {
    db = createTestDatabase();
    api = FakeJikanApi();
    anime = AnimeRepository(api: api, dao: db.animeDao);
    entries = EntriesRepository(dao: db.entriesDao);
    notified = [];
    delays = [];
    check = EpisodeCheck(
      anime: anime,
      entries: entries,
      notify: (change) async => notified.add(change),
      delay: (d) async => delays.add(d),
    );

    // Three cached anime with 12 episodes; 1 and 2 are being watched.
    await db.animeDao.upsertAll([testAnime(1), testAnime(2), testAnime(3)]);
    await entries
        .save(const ListEntry(animeId: 1, status: WatchStatus.watching));
    await entries
        .save(const ListEntry(animeId: 2, status: WatchStatus.watching));
    await entries
        .save(const ListEntry(animeId: 3, status: WatchStatus.planned));
  });
  tearDown(() => db.close());

  test('a new episode updates the database and posts a notification', () async {
    api.byId = {1: dto(1, episodes: 13), 2: dto(2)};

    expect(await check.run(), isTrue);

    expect(notified, hasLength(1));
    expect(notified.single.animeId, 1);
    expect(notified.single.message, '12 → 13 episodes');
    expect((await anime.getAnime(1))!.episodes, 13);
  });

  test('only Watching entries are checked, 400 ms apart', () async {
    api.byId = {1: dto(1), 2: dto(2), 3: dto(3, episodes: 24)};

    await check.run();

    expect(api.calls, unorderedEquals(['anime:1', 'anime:2']));
    expect(delays, [const Duration(milliseconds: 400)]);
    expect(notified, isEmpty);
  });

  test('no network: returns false so WorkManager retries', () async {
    api.error = DioException.connectionError(
      requestOptions: RequestOptions(path: '/anime/1'),
      reason: 'offline',
    );

    expect(await check.run(), isFalse);
    expect(notified, isEmpty);
  });

  test('HTTP 429: returns false so WorkManager retries', () async {
    api.error = rateLimitError();

    expect(await check.run(), isFalse);
  });

  test('an anime missing on the server is skipped, the rest still checked',
      () async {
    // Anime 1 is not in byId, so the fake answers 404.
    api.byId = {2: dto(2, status: 'Finished Airing')};

    expect(await check.run(), isTrue);
    expect(notified.single.animeId, 2);
  });

  test('debugRewind makes the next check find a change', () async {
    api.byId = {1: dto(1), 2: dto(2)};
    await anime.debugRewind(1);
    expect((await anime.getAnime(1))!.episodes, 11);

    await check.run();

    expect(notified.single.message, '11 → 12 episodes');
  });
}
