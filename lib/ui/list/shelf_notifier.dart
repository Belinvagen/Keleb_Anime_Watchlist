import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/list_entry.dart';
import '../../data/model/watch_status.dart';
import '../../data/repository/entries_repository.dart';
import '../../di/providers.dart';
import '../common/ui_state.dart';

/// State holder for one tab of My List (a "shelf"): the entries with one
/// [WatchStatus], newest first, straight from the database.
///
/// Deleting hides the row at once, before the database write finishes,
/// because a swiped-away `Dismissible` must leave the tree immediately.
class ShelfNotifier extends AutoDisposeFamilyNotifier<
    UiState<List<EntryWithAnime>>, WatchStatus> {
  /// Kept in a field so Undo still works after this tab was disposed
  /// (the snackbar can outlive the tab when the user switches tabs).
  late EntriesRepository _repository;
  List<EntryWithAnime>? _rows;

  /// Ids swiped away whose deletion the database has not reported yet.
  final Set<int> _hidden = {};

  @override
  UiState<List<EntryWithAnime>> build(WatchStatus status) {
    _repository = ref.watch(entriesRepositoryProvider);
    final subscription = _repository.watchByStatus(status).listen(
      (rows) {
        _rows = rows;
        // Forget hidden ids once the database no longer has them.
        _hidden.retainWhere((id) => rows.any((r) => r.anime.id == id));
        state = _compose();
      },
      onError: (Object _) => state = const UiError('Could not read your list.'),
    );
    ref.onDispose(subscription.cancel);
    return const UiLoading();
  }

  /// Removes [item] from the list. Returns the entry so the screen can
  /// offer Undo.
  Future<ListEntry> delete(EntryWithAnime item) async {
    _hidden.add(item.anime.id);
    state = _compose();
    await _repository.delete(item.anime.id);
    return item.entry;
  }

  /// Undo: puts the entry back where it was.
  Future<void> restore(ListEntry entry) async {
    _hidden.remove(entry.animeId);
    await _repository.restore(entry);
  }

  UiState<List<EntryWithAnime>> _compose() {
    final rows = _rows;
    if (rows == null) return const UiLoading();
    final visible = [
      for (final r in rows)
        if (!_hidden.contains(r.anime.id)) r,
    ];
    return visible.isEmpty ? const UiEmpty() : UiData(visible);
  }
}

final shelfProvider = NotifierProvider.autoDispose
    .family<ShelfNotifier, UiState<List<EntryWithAnime>>, WatchStatus>(
        ShelfNotifier.new);
