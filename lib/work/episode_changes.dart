import '../data/model/anime.dart';

/// What changed for one anime between two checks.
class EpisodeChange {
  const EpisodeChange({
    required this.animeId,
    required this.title,
    required this.oldEpisodes,
    required this.newEpisodes,
    required this.oldStatus,
    required this.newStatus,
  });

  final int animeId;
  final String title;
  final int? oldEpisodes;
  final int? newEpisodes;
  final String? oldStatus;
  final String? newStatus;

  bool get episodesChanged => oldEpisodes != newEpisodes;
  bool get statusChanged => oldStatus != newStatus;

  /// Body text of the notification.
  String get message {
    final parts = <String>[
      if (episodesChanged)
        newEpisodes == null
            ? 'Episode count is no longer known'
            : '${oldEpisodes ?? '?'} → $newEpisodes episodes',
      if (statusChanged) 'Now ${newStatus ?? 'unknown status'}',
    ];
    return parts.join(' · ');
  }

  @override
  bool operator ==(Object other) =>
      other is EpisodeChange &&
      other.animeId == animeId &&
      other.title == title &&
      other.oldEpisodes == oldEpisodes &&
      other.newEpisodes == newEpisodes &&
      other.oldStatus == oldStatus &&
      other.newStatus == newStatus;

  @override
  int get hashCode => Object.hash(
      animeId, title, oldEpisodes, newEpisodes, oldStatus, newStatus);

  @override
  String toString() => 'EpisodeChange($animeId, $message)';
}

/// Compares the stored row ([old]) with the fresh one from the API
/// ([updated]). Returns null when nothing the user cares about changed.
///
/// A pure function (no I/O), so it is easy to unit test.
/// Only the episode count and the airing status are compared; a new score
/// or synopsis is not worth a notification. When [old] is null (the anime
/// was never cached) there is nothing to compare against, so no change.
EpisodeChange? detectChanges(Anime? old, Anime updated) {
  if (old == null) return null;
  if (old.episodes == updated.episodes && old.status == updated.status) {
    return null;
  }
  return EpisodeChange(
    animeId: updated.id,
    title: updated.displayTitle,
    oldEpisodes: old.episodes,
    newEpisodes: updated.episodes,
    oldStatus: old.status,
    newStatus: updated.status,
  );
}
