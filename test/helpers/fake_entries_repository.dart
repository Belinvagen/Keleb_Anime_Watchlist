import 'dart:async';

import 'package:anime_watchlist/data/model/anime.dart';
import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/data/repository/entries_repository.dart';

import 'fake_anime_repository.dart';

/// In-memory [EntriesRepository] for widget tests.
class FakeEntriesRepository implements EntriesRepository {
  FakeEntriesRepository({
    List<ListEntry> entries = const [],
    List<Anime> anime = const [],
  }) {
    for (final a in anime) {
      _anime[a.id] = a;
    }
    for (final e in entries) {
      _entries[e.animeId] = e;
    }
  }

  final Map<int, ListEntry> _entries = {};
  final Map<int, Anime> _anime = {};
  final _changes = StreamController<void>.broadcast();

  /// Every entry passed to [save], in order.
  final List<ListEntry> saved = [];
  final List<int> deleted = [];

  Stream<T> _watch<T>(T Function() current) => Stream.multi((controller) {
        controller.add(current());
        final sub = _changes.stream.listen((_) => controller.add(current()));
        controller.onCancel = () {
          sub.cancel();
        };
      });

  @override
  Stream<List<EntryWithAnime>> watchByStatus(WatchStatus status) =>
      _watch(() => [
            for (final e in _entries.values)
              if (e.status == status)
                EntryWithAnime(
                  entry: e,
                  anime: _anime[e.animeId] ?? anime(e.animeId),
                ),
          ]);

  @override
  Future<List<ListEntry>> getByStatus(WatchStatus status) async => [
        for (final e in _entries.values)
          if (e.status == status) e
      ];

  @override
  Stream<ListEntry?> watchEntry(int animeId) => _watch(() => _entries[animeId]);

  @override
  Future<void> save(ListEntry entry) async {
    saved.add(entry);
    _entries[entry.animeId] = entry;
    _changes.add(null);
  }

  @override
  Future<void> restore(ListEntry entry) async {
    _entries[entry.animeId] = entry;
    _changes.add(null);
  }

  @override
  Future<void> delete(int animeId) async {
    deleted.add(animeId);
    _entries.remove(animeId);
    _changes.add(null);
  }
}
