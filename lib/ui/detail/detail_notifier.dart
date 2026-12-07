import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/anime.dart';
import '../../data/model/list_entry.dart';
import '../../data/remote/app_exception.dart';
import '../../di/providers.dart';
import '../common/ui_state.dart';

/// Everything the detail page draws for one anime.
class DetailState {
  const DetailState({
    required this.anime,
    this.entry,
    this.isRefreshing = false,
    this.offlineMessage,
  });

  final UiState<Anime> anime;

  /// The user's list entry, or null when the anime is not on the list.
  final ListEntry? entry;

  /// True while the full record is being fetched (cached data stays shown).
  final bool isRefreshing;

  /// Set when the fetch failed but a cached copy is shown.
  final String? offlineMessage;
}

/// State holder for the detail page of one anime (the family argument is
/// the anime id from the route).
///
/// Watches the cached anime and the user's entry in the database, and
/// fetches the full record from the network once when the page opens.
/// Same rules as Discover: cached data wins, an error is only shown when
/// there is nothing to fall back on.
class DetailNotifier extends AutoDisposeFamilyNotifier<DetailState, int> {
  Anime? _cached;

  /// False until the database stream has emitted once, so "not cached yet"
  /// and "not in the database" can be told apart.
  bool _loaded = false;
  ListEntry? _entry;
  Future<void>? _inFlight;
  String? _error;

  /// Becomes false when the page closes (the provider is auto-disposed).
  bool _alive = true;

  @override
  DetailState build(int animeId) {
    final animeSub =
        ref.watch(animeRepositoryProvider).watchAnime(animeId).listen((a) {
      _cached = a;
      _loaded = true;
      state = _compose();
    });
    final entrySub =
        ref.watch(entriesRepositoryProvider).watchEntry(animeId).listen((e) {
      _entry = e;
      state = _compose();
    });
    ref.onDispose(() {
      _alive = false;
      animeSub.cancel();
      entrySub.cancel();
    });

    _inFlight = _fetch();
    return _compose();
  }

  /// Fetches the full record again. Joins a running request.
  Future<void> refresh() {
    final running = _inFlight;
    if (running != null) return running;

    final future = _inFlight = _fetch();
    state = _compose();
    return future;
  }

  Future<void> _fetch() async {
    _error = null;
    try {
      final repository = ref.read(animeRepositoryProvider);
      await repository.refreshAnime(arg);
      _cached = await repository.watchAnime(arg).first;
      _loaded = true;
    } on AppException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unexpected error. Please try again.';
    } finally {
      _inFlight = null;
      // The page may have been closed while the request ran.
      if (_alive) state = _compose();
    }
  }

  DetailState _compose() {
    final anime = _cached;
    final refreshing = _inFlight != null;

    if (anime != null) {
      return DetailState(
        anime: UiData(anime),
        entry: _entry,
        isRefreshing: refreshing,
        offlineMessage: _error,
      );
    }

    final UiState<Anime> shown;
    if (!_loaded || refreshing) {
      shown = const UiLoading();
    } else if (_error != null) {
      shown = UiError(_error!);
    } else {
      shown = const UiEmpty();
    }
    return DetailState(anime: shown, entry: _entry, isRefreshing: refreshing);
  }
}

final detailProvider = NotifierProvider.autoDispose
    .family<DetailNotifier, DetailState, int>(DetailNotifier.new);
