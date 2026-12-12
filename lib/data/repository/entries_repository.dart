import '../local/entries_dao.dart';
import '../model/list_entry.dart';
import '../model/watch_status.dart';
import 'mappers.dart';

/// The user's list. Purely local: nothing here talks to the network.
class EntriesRepository {
  EntriesRepository({required EntriesDao dao, DateTime Function()? clock})
      : _dao = dao,
        _clock = clock ?? DateTime.now;

  final EntriesDao _dao;
  final DateTime Function() _clock;

  /// Entries on one shelf with their anime, most recently updated first.
  Stream<List<EntryWithAnime>> watchByStatus(WatchStatus status) {
    return _dao.watchByStatus(status).map(
          (rows) => [
            for (final row in rows)
              EntryWithAnime(
                entry: row.entry.toDomain(),
                anime: row.anime.toDomain(),
              ),
          ],
        );
  }

  /// One shelf right now (no stream). Used by the background check.
  Future<List<ListEntry>> getByStatus(WatchStatus status) async => [
        for (final row in await _dao.getByStatus(status)) row.toDomain(),
      ];

  /// The entry for one anime, or null when it is not on the list.
  Stream<ListEntry?> watchEntry(int animeId) =>
      _dao.watchEntry(animeId).map((row) => row?.toDomain());

  /// Adds or updates [entry] and stamps it with the current time.
  /// The anime must already be cached (foreign key).
  Future<void> save(ListEntry entry) {
    return _dao.upsert(entry.toCompanion(updatedAt: _clock()));
  }

  /// Puts a deleted [entry] back exactly as it was, keeping its original
  /// `updatedAt` so it returns to the same place in the list (used by Undo).
  Future<void> restore(ListEntry entry) {
    return _dao.upsert(
      entry.toCompanion(updatedAt: entry.updatedAt ?? _clock()),
    );
  }

  Future<void> delete(int animeId) => _dao.deleteEntry(animeId);
}
