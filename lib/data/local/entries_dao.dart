import 'package:drift/drift.dart';

import '../model/watch_status.dart';
import 'app_database.dart';
import 'tables.dart';

part 'entries_dao.g.dart';

/// A list entry together with the anime it belongs to (result of a join).
typedef EntryWithAnimeRow = ({ListEntryRow entry, AnimeRow anime});

/// Queries on the `list_entries` table.
@DriftAccessor(tables: [ListEntriesTable, AnimeTable])
class EntriesDao extends DatabaseAccessor<AppDatabase> with _$EntriesDaoMixin {
  EntriesDao(super.attachedDatabase);

  /// Adds the entry, or updates it if the anime is already on the list.
  Future<void> upsert(ListEntriesTableCompanion entry) {
    return into(listEntriesTable).insertOnConflictUpdate(entry);
  }

  /// Returns the number of deleted rows (0 or 1).
  Future<int> deleteEntry(int animeId) {
    return (delete(listEntriesTable)..where((e) => e.animeId.equals(animeId)))
        .go();
  }

  /// Entries on one shelf joined with their anime, most recently updated
  /// first. Emits again when either table changes.
  Stream<List<EntryWithAnimeRow>> watchByStatus(WatchStatus status) {
    final query = select(listEntriesTable).join([
      innerJoin(animeTable, animeTable.id.equalsExp(listEntriesTable.animeId)),
    ])
      ..where(listEntriesTable.status.equalsValue(status))
      ..orderBy([OrderingTerm.desc(listEntriesTable.updatedAt)]);

    return query.watch().map(
          (rows) => [
            for (final row in rows)
              (
                entry: row.readTable(listEntriesTable),
                anime: row.readTable(animeTable),
              ),
          ],
        );
  }

  /// The entry for one anime, or null when it is not on the list.
  Stream<ListEntryRow?> watchEntry(int animeId) {
    return (select(listEntriesTable)..where((e) => e.animeId.equals(animeId)))
        .watchSingleOrNull();
  }

  /// Snapshot of one shelf (used by the background check in part 12).
  Future<List<ListEntryRow>> getByStatus(WatchStatus status) {
    return (select(listEntriesTable)
          ..where((e) => e.status.equalsValue(status)))
        .get();
  }
}
