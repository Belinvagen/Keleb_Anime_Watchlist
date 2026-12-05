/// An anime as the app sees it. Screens use this, never a DTO or a drift row.
class Anime {
  const Anime({
    required this.id,
    required this.title,
    this.titleEnglish,
    this.imageUrl,
    this.synopsis,
    this.type,
    this.episodes,
    this.status,
    this.score,
    this.year,
  });

  /// MyAnimeList id.
  final int id;

  /// Romanized original title (always present).
  final String title;
  final String? titleEnglish;
  final String? imageUrl;
  final String? synopsis;
  final String? type;

  /// Total episodes, or null when not known yet.
  final int? episodes;
  final String? status;
  final double? score;
  final int? year;

  /// English title when there is one, otherwise the original title.
  String get displayTitle => (titleEnglish != null && titleEnglish!.isNotEmpty)
      ? titleEnglish!
      : title;

  @override
  bool operator ==(Object other) =>
      other is Anime &&
      other.id == id &&
      other.title == title &&
      other.titleEnglish == titleEnglish &&
      other.imageUrl == imageUrl &&
      other.synopsis == synopsis &&
      other.type == type &&
      other.episodes == episodes &&
      other.status == status &&
      other.score == score &&
      other.year == year;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        titleEnglish,
        imageUrl,
        synopsis,
        type,
        episodes,
        status,
        score,
        year,
      );

  @override
  String toString() => 'Anime($id, $title)';
}
