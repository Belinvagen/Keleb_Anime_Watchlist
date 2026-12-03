import 'package:anime_watchlist/data/local/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  test('watchDiscover emits again after an insert', () async {
    final emissions = db.animeDao
        .watchDiscover()
        .map((rows) => rows.map((r) => r.id).toList());

    final expectation = expectLater(
      emissions,
      emitsInOrder([
        isEmpty,
        [1, 2],
      ]),
    );

    // Let the first (empty) emission happen before writing.
    await pumpEventQueue();
    await db.animeDao.upsertAll([
      testAnime(2, discoverOrder: 1),
      testAnime(1, discoverOrder: 0),
    ]);

    await expectation;
  });

  test('watchDiscover is ordered by discoverOrder and skips other rows',
      () async {
    await db.animeDao.upsertAll([
      testAnime(10, discoverOrder: 2),
      testAnime(20, discoverOrder: 0),
      testAnime(30), // a search result, not in the feed
      testAnime(40, discoverOrder: 1),
    ]);

    final feed = await db.animeDao.watchDiscover().first;
    expect(feed.map((r) => r.id), [20, 40, 10]);
  });

  test('upsert updates existing rows and keeps absent columns', () async {
    await db.animeDao.upsertAll([testAnime(1, discoverOrder: 5)]);

    // A search result for the same anime: new data, discoverOrder absent.
    await db.animeDao.upsertAll([
      AnimeTableCompanion.insert(
        id: const Value(1),
        title: 'Renamed',
        episodes: const Value(24),
        lastFetched: DateTime(2026, 12, 2),
      ),
    ]);

    final row = await db.animeDao.getById(1);
    expect(row!.title, 'Renamed');
    expect(row.episodes, 24);
    expect(row.discoverOrder, 5, reason: 'absent column must not be cleared');
  });

  test('clearDiscoverOrder empties the feed but keeps the cache', () async {
    await db.animeDao.upsertAll([testAnime(1, discoverOrder: 0)]);

    await db.animeDao.clearDiscoverOrder();

    expect(await db.animeDao.watchDiscover().first, isEmpty);
    expect(await db.animeDao.getById(1), isNotNull);
  });

  test('watchById emits null, then the row once it is cached', () async {
    final expectation = expectLater(
      db.animeDao.watchById(7).map((row) => row?.title),
      emitsInOrder([isNull, 'Seven']),
    );

    await pumpEventQueue();
    await db.animeDao.upsertAll([testAnime(7, title: 'Seven')]);

    await expectation;
  });
}
