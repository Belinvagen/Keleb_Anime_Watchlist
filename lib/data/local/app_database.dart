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
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: databaseName));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (details) async {
          // SQLite ignores REFERENCES unless this is switched on per connection.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
