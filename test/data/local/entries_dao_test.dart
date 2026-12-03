import 'package:anime_watchlist/data/local/app_database.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

ListEntriesTableCompanion entry(
  int animeId,
  WatchStatus status, {
  int episodesWatched = 0,
  int? rating,
  DateTime? updatedAt,
}) {
  return ListEntriesTableCompanion.insert(
    animeId: Value(animeId),
    status: status,
    episodesWatched: Value(episodesWatched),
    rating: Value(rating),
    updatedAt: updatedAt ?? DateTime(2026, 12, 1),
  );
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = createTestDatabase();
    await db.animeDao.upsertAll([
      testAnime(1, title: 'One'),
      testAnime(2, title: 'Two'),
      testAnime(3, title: 'Three'),
    ]);
  });
  tearDown(() => db.close());

  test('watchByStatus joins the anime and filters by status', () async {
    await db.entriesDao.upsert(
      entry(1, WatchStatus.watching, updatedAt: DateTime(2026, 12, 1)),
    );
    await db.entriesDao.upsert(
      entry(2, WatchStatus.watching, updatedAt: DateTime(2026, 12, 3)),
    );
    await db.entriesDao.upsert(entry(3, WatchStatus.planned));

    final watching =
        await db.entriesDao.watchByStatus(WatchStatus.watching).first;

    // Newest update first, with the joined anime title.
    expect(watching.map((e) => e.anime.title), ['Two', 'One']);
    expect(watching.first.entry.status, WatchStatus.watching);
  });

  test('watchByStatus emits again when an entry moves shelf', () async {
    await db.entriesDao.upsert(entry(1, WatchStatus.watching));

    final expectation = expectLater(
      db.entriesDao
          .watchByStatus(WatchStatus.completed)
          .map((list) => list.length),
      emitsInOrder([0, 1]),
    );

    await pumpEventQueue();
    await db.entriesDao.upsert(
      entry(1, WatchStatus.completed, episodesWatched: 12),
    );

    await expectation;
  });

  test('upsert updates an existing entry instead of adding a second one',
      () async {
    await db.entriesDao.upsert(entry(1, WatchStatus.watching));
    await db.entriesDao.upsert(
      entry(1, WatchStatus.watching, episodesWatched: 5, rating: 8),
    );

    final row = await db.entriesDao.watchEntry(1).first;
    expect(row!.episodesWatched, 5);
    expect(row.rating, 8);
    expect(await db.entriesDao.getByStatus(WatchStatus.watching), hasLength(1));
  });

  test('deleteEntry removes the entry', () async {
    await db.entriesDao.upsert(entry(1, WatchStatus.planned));

    expect(await db.entriesDao.deleteEntry(1), 1);
    expect(await db.entriesDao.watchEntry(1).first, isNull);
  });

  test('re-upserting an anime keeps its list entry', () async {
    // insertOrReplace would delete the anime row and break this.
    await db.entriesDao.upsert(entry(1, WatchStatus.watching));

    await db.animeDao.upsertAll([testAnime(1, title: 'One (updated)')]);

    final watching =
        await db.entriesDao.watchByStatus(WatchStatus.watching).first;
    expect(watching.single.anime.title, 'One (updated)');
  });

  test('foreign key rejects an entry for an unknown anime', () async {
    await expectLater(
      db.entriesDao.upsert(entry(999, WatchStatus.planned)),
      throwsA(isA<Exception>()),
    );
  });

  test('check constraint rejects a rating outside 1-10', () async {
    await expectLater(
      db.entriesDao.upsert(entry(1, WatchStatus.completed, rating: 11)),
      throwsA(isA<Exception>()),
    );
  });
}
