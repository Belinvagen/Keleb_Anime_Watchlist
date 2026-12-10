import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/anime.dart';
import '../../data/remote/app_exception.dart';
import '../../di/providers.dart';
import '../common/ui_state.dart';

/// Everything the Discover screen draws.
class DiscoverState {
  const DiscoverState({
    required this.feed,
    this.isRefreshing = false,
    this.offlineMessage,
  });

  final UiState<List<Anime>> feed;

  /// True while a network refresh runs (the cached list stays visible).
  final bool isRefreshing;

  /// Set when the last refresh failed but cached data is shown, so the
  /// screen shows a small "offline" banner instead of a full error.
  final String? offlineMessage;
}

/// State holder for Discover. Watches the cached feed in the database and
/// refreshes it from the network on first load and on pull-to-refresh.
///
/// * cached rows exist -> show them (plus a banner if the refresh failed);
/// * no rows, refresh running -> loading;
/// * no rows, refresh failed -> error with retry;
/// * no rows, refresh succeeded -> empty.
class DiscoverNotifier extends Notifier<DiscoverState> {
  /// Latest rows from the database; null until the first emission.
  List<Anime>? _cached;

  /// The running refresh, so a second call joins it instead of starting
  /// another request.
  Future<void>? _inFlight;

  String? _error;

  /// When the feed was last refreshed successfully (null: never).
  DateTime? _lastRefreshed;

  /// How old the feed may get before [refreshIfStale] fetches it again.
  static const staleAfter = Duration(minutes: 5);

  @override
  DiscoverState build() {
    final repository = ref.watch(animeRepositoryProvider);
    final subscription = repository.watchDiscover().listen((rows) {
      _cached = rows;
      state = _compose();
    });
    ref.onDispose(subscription.cancel);

    // First load: fetch fresh data straight away.
    _inFlight = _fetch();
    return _compose();
  }

  /// Fetches the feed from the network. A call while one is already running
  /// joins it instead of sending another request. Completes when done, so a
  /// `RefreshIndicator` can await it.
  Future<void> refresh() {
    final running = _inFlight;
    if (running != null) return running;

    final future = _inFlight = _fetch();
    state = _compose(); // now shows the spinner / refreshing flag
    return future;
  }

  /// Called when the app comes back to the foreground. Refreshes only when
  /// the last successful refresh is older than [staleAfter] (or never
  /// happened), so switching apps quickly does not spam the API.
  /// Returns true when a refresh was started.
  bool refreshIfStale() {
    final last = _lastRefreshed;
    final now = ref.read(clockProvider)();
    if (last != null && now.difference(last) < staleAfter) return false;
    unawaited(refresh());
    return true;
  }

  /// Does the work. Touches `state` only after its first `await`, by which
  /// time [_inFlight] has been set by the caller.
  Future<void> _fetch() async {
    _error = null;
    try {
      final repository = ref.read(animeRepositoryProvider);
      await repository.refreshDiscover();
      _lastRefreshed = ref.read(clockProvider)();
      // Read the fresh rows now instead of waiting for the stream, so the
      // screen never flashes "empty" between the write and the emission.
      _cached = await repository.watchDiscover().first;
    } on AppException catch (e) {
      _error = e.message;
    } catch (_) {
      // Anything unexpected must not crash the screen during the demo.
      _error = 'Unexpected error. Please try again.';
    } finally {
      _inFlight = null;
      state = _compose();
    }
  }

  DiscoverState _compose() {
    final rows = _cached;
    final refreshing = _inFlight != null;

    if (rows != null && rows.isNotEmpty) {
      return DiscoverState(
        feed: UiData(rows),
        isRefreshing: refreshing,
        offlineMessage: _error,
      );
    }

    final UiState<List<Anime>> feed;
    if (rows == null || refreshing) {
      feed = const UiLoading();
    } else if (_error != null) {
      feed = UiError(_error!);
    } else {
      feed = const UiEmpty();
    }
    return DiscoverState(feed: feed, isRefreshing: refreshing);
  }
}

final discoverProvider =
    NotifierProvider<DiscoverNotifier, DiscoverState>(DiscoverNotifier.new);
