import 'package:drift/drift.dart' show Value;

import '../local/anime_dao.dart';
import '../model/anime.dart';
import '../remote/dto/anime_dto.dart';
import '../remote/kitsu_api.dart';
import '../remote/safe_call.dart';
import 'mappers.dart';

/// Single source of truth for anime data.
///
/// Offline-first: screens only ever *watch* the database. The `refresh...`
/// methods fetch from Kitsu and write into the database, and the open
/// streams then emit the new data by themselves. If a fetch fails, the
/// cached rows are left untouched and an `AppException` is thrown.
class AnimeRepository {
  AnimeRepository({
    required KitsuApi api,
    required AnimeDao dao,
    DateTime Function()? clock,
  })  : _api = api,
        _dao = dao,
        _clock = clock ?? DateTime.now;

  final KitsuApi _api;
  final AnimeDao _dao;
  final DateTime Function() _clock;

  /// The Discover feed from the cache, in feed order.
  Stream<List<Anime>> watchDiscover() => _dao
      .watchDiscover()
      .map((rows) => [for (final row in rows) row.toDomain()]);

  /// One cached anime, or null until it has been fetched.
  Stream<Anime?> watchAnime(int id) =>
      _dao.watchById(id).map((row) => row?.toDomain());

  /// One cached anime right now (no stream), or null when not cached.
  Future<Anime?> getAnime(int id) async => (await _dao.getById(id))?.toDomain();

  /// Debug only: makes the cached row look one episode behind, so the next
  /// background check finds a "new" episode. When the episode count is
  /// unknown, the status is changed instead. Returns false if not cached.
  Future<bool> debugRewind(int id) async {
    final row = await _dao.getById(id);
    if (row == null) return false;
    final episodes = row.episodes;
    if (episodes != null && episodes > 0) {
      await _dao.updateEpisodeInfo(id,
          episodes: episodes - 1, status: row.status);
    } else {
      await _dao.updateEpisodeInfo(id,
          episodes: episodes, status: 'Not yet aired');
    }
    return true;
  }

  /// Downloads this season's anime (most popular first) and replaces the
  /// Discover feed. The season comes from today's date.
  ///
  /// Clearing the old positions and writing the new ones happens in one
  /// transaction, so the screen never sees a half-written feed.
  Future<void> refreshDiscover() async {
    final (:season, :year) = seasonAt(_clock());
    final response = await safeCall(() => _api.getSeason(season, year));
    final items = _withoutDuplicates(response.data);
    final now = _clock();

    await _dao.transaction(() async {
      await _dao.clearDiscoverOrder();
      await _dao.upsertAll([
        for (var i = 0; i < items.length; i++)
          items[i].toCompanion(fetchedAt: now, discoverOrder: Value(i)),
      ]);
    });
  }

  /// Downloads the full details of one anime into the cache.
  /// Its position in the Discover feed (if any) is kept.
  Future<void> refreshAnime(int id) async {
    final response = await safeCall(() => _api.getAnime(id));
    await _dao.upsertAll([response.data.toCompanion(fetchedAt: _clock())]);
  }

  /// Searches the catalog. Results are cached too, so opening one works
  /// offline later, but they are not added to the Discover feed.
  Future<List<Anime>> search(String query) async {
    final response = await safeCall(() => _api.searchAnime(query));
    final items = _withoutDuplicates(response.data);
    final now = _clock();
    await _dao.upsertAll([
      for (final item in items) item.toCompanion(fetchedAt: now),
    ]);
    return [for (final item in items) item.toDomain()];
  }

  /// Drops adult titles and any anime listed twice in one page.
  List<AnimeDto> _withoutDuplicates(List<AnimeDto> items) {
    final seen = <int>{};
    return [
      for (final item in items)
        if (!item.isAdult && seen.add(item.id)) item,
    ];
  }
}
