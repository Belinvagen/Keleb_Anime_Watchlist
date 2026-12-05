import 'anime.dart';
import 'watch_status.dart';

/// The user's tracking data for one anime.
class ListEntry {
  const ListEntry({
    required this.animeId,
    required this.status,
    this.episodesWatched = 0,
    this.rating,
    this.notes,
    this.updatedAt,
  });

  final int animeId;
  final WatchStatus status;
  final int episodesWatched;

  /// 1-10, or null when not rated.
  final int? rating;
  final String? notes;

  /// Set by the repository when the entry is saved.
  final DateTime? updatedAt;

  ListEntry copyWith({
    WatchStatus? status,
    int? episodesWatched,
    int? Function()? rating,
    String? Function()? notes,
  }) {
    return ListEntry(
      animeId: animeId,
      status: status ?? this.status,
      episodesWatched: episodesWatched ?? this.episodesWatched,
      rating: rating != null ? rating() : this.rating,
      notes: notes != null ? notes() : this.notes,
      updatedAt: updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ListEntry &&
      other.animeId == animeId &&
      other.status == status &&
      other.episodesWatched == episodesWatched &&
      other.rating == rating &&
      other.notes == notes &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      Object.hash(animeId, status, episodesWatched, rating, notes, updatedAt);

  @override
  String toString() =>
      'ListEntry($animeId, ${status.name}, $episodesWatched eps)';
}

/// A list entry plus the anime it belongs to, for the My List screen.
class EntryWithAnime {
  const EntryWithAnime({required this.entry, required this.anime});

  final ListEntry entry;
  final Anime anime;

  @override
  bool operator ==(Object other) =>
      other is EntryWithAnime && other.entry == entry && other.anime == anime;

  @override
  int get hashCode => Object.hash(entry, anime);
}
