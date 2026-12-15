import '../data/model/watch_status.dart';
import '../data/remote/app_exception.dart';
import '../data/repository/anime_repository.dart';
import '../data/repository/entries_repository.dart';
import 'episode_changes.dart';

/// The work done by one background run: refresh every anime on the
/// Watching shelf and report what changed.
///
/// It only uses repositories, so the same class runs in the WorkManager
/// isolate (with its own database and Dio) and in tests (with an
/// in-memory database and a fake API).
class EpisodeCheck {
  EpisodeCheck({
    required AnimeRepository anime,
    required EntriesRepository entries,
    required Future<void> Function(EpisodeChange change) notify,
    this.gap = const Duration(milliseconds: 400),
    Future<void> Function(Duration)? delay,
  })  : _anime = anime,
        _entries = entries,
        _notify = notify,
        _delay = delay ?? Future.delayed;

  final AnimeRepository _anime;
  final EntriesRepository _entries;
  final Future<void> Function(EpisodeChange change) _notify;
  final Future<void> Function(Duration) _delay;

  /// Pause between two API calls, so a long Watching list never floods the
  /// API (and never triggers an HTTP 429 "too many requests").
  final Duration gap;

  /// Returns true when the run is finished, false when WorkManager should
  /// retry later (no network, or the API answered 429 "too many requests").
  ///
  /// Other errors for a single anime (for example a 404 because it was
  /// removed from Kitsu) skip that anime and carry on.
  Future<bool> run() async {
    final watching = await _entries.getByStatus(WatchStatus.watching);

    for (var i = 0; i < watching.length; i++) {
      if (i > 0) await _delay(gap);
      final id = watching[i].animeId;

      final before = await _anime.getAnime(id);
      try {
        // Writes the fresh row into the database; open screens update.
        await _anime.refreshAnime(id);
      } on NetworkException {
        return false;
      } on RateLimitedException {
        return false;
      } on AppException {
        continue;
      }
      final after = await _anime.getAnime(id);
      if (after == null) continue;

      final change = detectChanges(before, after);
      if (change != null) await _notify(change);
    }
    return true;
  }
}
