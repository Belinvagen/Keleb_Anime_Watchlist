import 'dart:async';

import 'package:anime_watchlist/data/model/anime.dart';
import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/data/repository/anime_repository.dart';

/// In-memory [AnimeRepository] for widget tests. No network, no database.
class FakeAnimeRepository implements AnimeRepository {
  FakeAnimeRepository({List<Anime> cached = const []}) : _feed = cached;

  List<Anime> _feed;
  final _feedChanges = StreamController<List<Anime>>.broadcast();
  final Map<int, Anime> _byId = {};

  /// What the next successful [refreshDiscover] writes to the feed.
  List<Anime>? nextFeed;

  /// When set, [refreshDiscover] throws this.
  AppException? refreshError;

  /// When set, [refreshDiscover] waits for it, so a test can see the
  /// loading state.
  Completer<void>? refreshGate;

  int refreshCount = 0;

  /// What [refreshAnime] writes for an id (the "full record").
  final Map<int, Anime> details = {};

  /// When set, [refreshAnime] throws this.
  AppException? refreshAnimeError;
  int refreshAnimeCount = 0;

  /// Every query passed to [search], in order.
  final List<String> searches = [];

  /// What [search] returns per query (empty list when missing).
  final Map<String, List<Anime>> searchResults = {};

  /// When set, [search] throws this.
  AppException? searchError;

  /// When set, [search] waits for it, so a test can look at the state
  /// while a request runs.
  Completer<void>? searchGate;

  /// Replaces the cached feed, like a database write would.
  void setFeed(List<Anime> feed) {
    _feed = feed;
    _feedChanges.add(feed);
  }

  /// Emits the current value first, then every change.
  Stream<T> _watch<T>(T Function() current) => Stream.multi((controller) {
        controller.add(current());
        final sub =
            _feedChanges.stream.listen((_) => controller.add(current()));
        // Don't return the cancel future: under the widget-test fake clock
        // it never completes, which would hang `stream.first`.
        controller.onCancel = () {
          sub.cancel();
        };
      });

  @override
  Stream<List<Anime>> watchDiscover() => _watch(() => _feed);

  @override
  Stream<Anime?> watchAnime(int id) =>
      _watch(() => _byId[id] ?? _feed.where((a) => a.id == id).firstOrNull);

  @override
  Future<void> refreshDiscover() async {
    refreshCount++;
    await refreshGate?.future;
    final error = refreshError;
    if (error != null) throw error;
    final next = nextFeed;
    if (next != null) setFeed(next);
  }

  @override
  Future<void> refreshAnime(int id) async {
    refreshAnimeCount++;
    final error = refreshAnimeError;
    if (error != null) throw error;
    final detail = details[id];
    if (detail != null) {
      _byId[id] = detail;
      _feedChanges.add(_feed);
    }
  }

  @override
  Future<Anime?> getAnime(int id) async =>
      _byId[id] ?? _feed.where((a) => a.id == id).firstOrNull;

  /// Ids passed to [debugRewind].
  final List<int> rewound = [];

  @override
  Future<bool> debugRewind(int id) async {
    rewound.add(id);
    return true;
  }

  @override
  Future<List<Anime>> search(String query) async {
    searches.add(query);
    await searchGate?.future;
    final error = searchError;
    if (error != null) throw error;
    return searchResults[query] ?? [];
  }
}

/// A domain [Anime] with defaults; no image so tests never hit the network.
Anime anime(
  int id, {
  String? title,
  double? score = 8.5,
  String? synopsis,
}) =>
    Anime(
      id: id,
      title: title ?? 'Anime $id',
      synopsis: synopsis,
      type: 'TV',
      episodes: 12,
      status: 'Currently Airing',
      score: score,
      year: 2026,
    );
