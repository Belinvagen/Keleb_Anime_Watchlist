import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../model/watch_status.dart';
import 'anime_dao.dart';
import 'entries_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

const String databaseName = 'anime_watchlist';

/// The app's SQLite database (drift). Two tables: `anime` and `list_entries`.
@DriftDatabase(
  tables: [AnimeTable, ListEntriesTable],
  daos: [AnimeDao, EntriesDao],
)
class AppDatabase extends _$AppDatabase {
  /// [executor] decides where the data lives. Tests pass
  /// `NativeDatabase.memory()`; the app uses [AppDatabase.open].
  AppDatabase(super.executor);

  /// Opens the on-device database file.
  ///
  /// Both the UI isolate and the background worker (part 12) call this.
  /// `shareAcrossIsolates` makes them talk to one drift server isolate
  /// instead of opening the file twice, so writes never hit "database is
  /// locked" and the UI's streams see the worker's updates.
  factory AppDatabase.open() => AppDatabase(
        driftDatabase(
          name: databaseName,
          native: const DriftNativeOptions(shareAcrossIsolates: true),
        ),
      );

  /// 1: anime ids were MyAnimeList ids (Jikan API).
  /// 2: anime ids are Kitsu ids. Same tables, different numbering.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Rows saved under MyAnimeList ids would point at the wrong
            // Kitsu anime, so the cache and the list start over.
            await delete(listEntriesTable).go();
            await delete(animeTable).go();
          }
        },
        beforeOpen: (details) async {
          // SQLite ignores REFERENCES unless this is switched on per connection.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
