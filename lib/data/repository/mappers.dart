import 'package:drift/drift.dart';

import '../local/app_database.dart';
import '../model/anime.dart';
import '../model/list_entry.dart';
import '../remote/dto/anime_dto.dart';

/// Conversions between the three shapes of data:
/// API DTO -> database row -> domain model.
extension AnimeDtoMapping on AnimeDto {
  /// A row to upsert. Leave [discoverOrder] out to keep the stored value.
  AnimeTableCompanion toCompanion({
    required DateTime fetchedAt,
    Value<int?> discoverOrder = const Value.absent(),
  }) {
    return AnimeTableCompanion.insert(
      id: Value(malId),
      title: (title == null || title!.isEmpty) ? 'Untitled' : title!,
      titleEnglish: Value(titleEnglish),
      imageUrl: Value(imageUrl),
      synopsis: Value(synopsis),
      type: Value(type),
      episodes: Value(episodes),
      status: Value(status),
      score: Value(score),
      year: Value(year),
      lastFetched: fetchedAt,
      discoverOrder: discoverOrder,
    );
  }

  Anime toDomain() => Anime(
        id: malId,
        title: (title == null || title!.isEmpty) ? 'Untitled' : title!,
        titleEnglish: titleEnglish,
        imageUrl: imageUrl,
        synopsis: synopsis,
        type: type,
        episodes: episodes,
        status: status,
        score: score,
        year: year,
      );
}

extension AnimeRowMapping on AnimeRow {
  Anime toDomain() => Anime(
        id: id,
        title: title,
        titleEnglish: titleEnglish,
        imageUrl: imageUrl,
        synopsis: synopsis,
        type: type,
        episodes: episodes,
        status: status,
        score: score,
        year: year,
      );
}

extension ListEntryRowMapping on ListEntryRow {
  ListEntry toDomain() => ListEntry(
        animeId: animeId,
        status: status,
        episodesWatched: episodesWatched,
        rating: rating,
        notes: notes,
        updatedAt: updatedAt,
      );
}

extension ListEntryMapping on ListEntry {
  ListEntriesTableCompanion toCompanion({required DateTime updatedAt}) {
    return ListEntriesTableCompanion.insert(
      animeId: Value(animeId),
      status: status,
      episodesWatched: Value(episodesWatched),
      rating: Value(rating),
      notes: Value(notes),
      updatedAt: updatedAt,
    );
  }
}
