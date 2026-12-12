import 'package:drift/drift.dart';

import 'app_database.dart';
import 'tables.dart';

part 'anime_dao.g.dart';

/// Queries on the `anime` table.
@DriftAccessor(tables: [AnimeTable])
class AnimeDao extends DatabaseAccessor<AppDatabase> with _$AnimeDaoMixin {
  AnimeDao(super.attachedDatabase);

  /// Inserts new rows and updates existing ones in one batch.
  ///
  /// Uses "insert on conflict update" (an SQL upsert), not "insert or
  /// replace": a replace deletes the old row first, which would break the
  /// foreign key from `list_entries`. Columns left as `Value.absent()` in a
  /// companion keep their stored value.
  Future<void> upsertAll(List<AnimeTableCompanion> rows) {
    return batch((b) => b.insertAllOnConflictUpdate(animeTable, rows));
  }

  /// Removes every anime from the Discover feed (rows stay cached).
  Future<void> clearDiscoverOrder() {
    return update(animeTable)
        .write(const AnimeTableCompanion(discoverOrder: Value(null)));
  }

  /// The Discover feed, in feed order. Emits again whenever the table changes.
  Stream<List<AnimeRow>> watchDiscover() {
    final query = select(animeTable)
      ..where((a) => a.discoverOrder.isNotNull())
      ..orderBy([(a) => OrderingTerm.asc(a.discoverOrder)]);
    return query.watch();
  }

  /// One anime, or null while it is not cached yet.
  Stream<AnimeRow?> watchById(int id) {
    return (select(animeTable)..where((a) => a.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<AnimeRow?> getById(int id) {
    return (select(animeTable)..where((a) => a.id.equals(id)))
        .getSingleOrNull();
  }

  /// Overwrites only the episode count and airing status of one anime.
  /// Used by the debug "pretend an episode is missing" action.
  Future<void> updateEpisodeInfo(
    int id, {
    required int? episodes,
    required String? status,
  }) {
    return (update(animeTable)..where((a) => a.id.equals(id))).write(
      AnimeTableCompanion(episodes: Value(episodes), status: Value(status)),
    );
  }
}
