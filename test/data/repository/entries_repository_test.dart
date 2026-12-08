import 'package:anime_watchlist/data/local/app_database.dart';
import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/data/repository/entries_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late EntriesRepository repository;
  var now = DateTime(2026, 12, 5, 10);

  setUp(() async {
    db = createTestDatabase();
    repository = EntriesRepository(dao: db.entriesDao, clock: () => now);
    await db.animeDao.upsertAll([
      testAnime(1, title: 'One'),
      testAnime(2, title: 'Two'),
    ]);
  });
  tearDown(() => db.close());

  test('save adds an entry that watchByStatus returns with its anime',
      () async {
    await repository.save(
      const ListEntry(animeId: 1, status: WatchStatus.watching),
    );

    final watching = await repository.watchByStatus(WatchStatus.watching).first;

    expect(watching, hasLength(1));
    expect(watching.single.anime.title, 'One');
    expect(watching.single.entry.updatedAt, now);
  });

  test('saving again updates the entry and its timestamp', () async {
    await repository.save(
      const ListEntry(animeId: 1, status: WatchStatus.watching),
    );

    now = DateTime(2026, 12, 6);
    await repository.save(
      const ListEntry(
        animeId: 1,
        status: WatchStatus.completed,
        episodesWatched: 12,
        rating: 9,
        notes: 'Great',
      ),
    );

    final entry = await repository.watchEntry(1).first;
    expect(entry!.status, WatchStatus.completed);
    expect(entry.episodesWatched, 12);
    expect(entry.rating, 9);
    expect(entry.notes, 'Great');
    expect(entry.updatedAt, DateTime(2026, 12, 6));
    expect(await repository.watchByStatus(WatchStatus.watching).first, isEmpty);
  });

  test('delete removes the entry', () async {
    await repository.save(
      const ListEntry(animeId: 2, status: WatchStatus.planned),
    );

    await repository.delete(2);

    expect(await repository.watchEntry(2).first, isNull);
  });

  test('restore puts an entry back with its original timestamp', () async {
    await repository.save(
      const ListEntry(animeId: 1, status: WatchStatus.watching),
    );
    final saved = (await repository.watchEntry(1).first)!;
    await repository.delete(1);

    now = now.add(const Duration(hours: 1));
    await repository.restore(saved);

    expect(await repository.watchEntry(1).first, saved);
    expect(saved.updatedAt, isNot(now));
  });
}
