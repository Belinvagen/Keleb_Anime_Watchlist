import 'package:drift/drift.dart';

import '../model/watch_status.dart';

/// Cached anime from Jikan. Filled by Discover refreshes, detail loads and
/// search results; screens read only from here (offline-first).
@DataClassName('AnimeRow')
class AnimeTable extends Table {
  @override
  String get tableName => 'anime';

  /// MyAnimeList id (`mal_id`). Not auto-incremented: it comes from the API.
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get titleEnglish => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get synopsis => text().nullable()();
  TextColumn get type => text().nullable()();
  IntColumn get episodes => integer().nullable()();
  TextColumn get status => text().nullable()();
  RealColumn get score => real().nullable()();
  IntColumn get year => integer().nullable()();

  /// When this row was last written from the API.
  DateTimeColumn get lastFetched => dateTime()();

  /// Position in the Discover feed, or null when the anime is not in it
  /// (for example a search result or an old season).
  IntColumn get discoverOrder => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The user's own list: one row per anime they track.
@DataClassName('ListEntryRow')
class ListEntriesTable extends Table {
  @override
  String get tableName => 'list_entries';

  IntColumn get animeId => integer().references(AnimeTable, #id)();
  TextColumn get status => textEnum<WatchStatus>()();
  IntColumn get episodesWatched => integer().withDefault(const Constant(0))();

  /// Personal score 1-10, or null when not rated.
  IntColumn get rating => integer().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {animeId};

  @override
  List<String> get customConstraints => [
        'CHECK (rating IS NULL OR rating BETWEEN 1 AND 10)',
        'CHECK (episodes_watched >= 0)',
      ];
}
