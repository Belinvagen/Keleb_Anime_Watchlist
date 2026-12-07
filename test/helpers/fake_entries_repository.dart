import 'dart:async';

import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/data/repository/entries_repository.dart';

/// In-memory [EntriesRepository] for widget tests.
class FakeEntriesRepository implements EntriesRepository {
  FakeEntriesRepository({List<ListEntry> entries = const []}) {
    for (final e in entries) {
      _entries[e.animeId] = e;
    }
  }

  final Map<int, ListEntry> _entries = {};
  final _changes = StreamController<void>.broadcast();

  Stream<T> _watch<T>(T Function() current) => Stream.multi((controller) {
        controller.add(current());
        final sub = _changes.stream.listen((_) => controller.add(current()));
        controller.onCancel = () {
          sub.cancel();
        };
      });

  @override
  Stream<List<EntryWithAnime>> watchByStatus(WatchStatus status) =>
      _watch(() => const <EntryWithAnime>[]);

  @override
  Stream<ListEntry?> watchEntry(int animeId) => _watch(() => _entries[animeId]);

  @override
  Future<void> save(ListEntry entry) async {
    _entries[entry.animeId] = entry;
    _changes.add(null);
  }

  @override
  Future<void> delete(int animeId) async {
    _entries.remove(animeId);
    _changes.add(null);
  }
}
