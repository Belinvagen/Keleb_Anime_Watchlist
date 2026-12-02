import 'package:json_annotation/json_annotation.dart';

part 'anime_dto.g.dart';

/// One anime as returned by Jikan v4 (`/anime/{id}`, `/seasons/now`, ...).
///
/// Only the fields the app uses are mapped. Everything except the id is
/// nullable because Jikan leaves many fields empty for upcoming shows.
@JsonSerializable(fieldRename: FieldRename.snake)
class AnimeDto {
  const AnimeDto({
    required this.malId,
    this.title,
    this.titleEnglish,
    this.images,
    this.synopsis,
    this.type,
    this.episodes,
    this.status,
    this.airing,
    this.score,
    this.year,
  });

  factory AnimeDto.fromJson(Map<String, dynamic> json) =>
      _$AnimeDtoFromJson(json);

  /// MyAnimeList id, used as the primary key everywhere in the app.
  final int malId;
  final String? title;
  final String? titleEnglish;
  final ImagesDto? images;
  final String? synopsis;

  /// "TV", "Movie", "OVA", ...
  final String? type;

  /// Total episode count. Null while a show is still airing with no known end.
  final int? episodes;

  /// "Currently Airing", "Finished Airing" or "Not yet aired".
  final String? status;
  final bool? airing;
  final double? score;
  final int? year;

  /// Best available poster URL (large JPG first).
  String? get imageUrl =>
      images?.jpg?.largeImageUrl ??
      images?.jpg?.imageUrl ??
      images?.webp?.imageUrl;

  Map<String, dynamic> toJson() => _$AnimeDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ImagesDto {
  const ImagesDto({this.jpg, this.webp});

  factory ImagesDto.fromJson(Map<String, dynamic> json) =>
      _$ImagesDtoFromJson(json);

  final ImageUrlsDto? jpg;
  final ImageUrlsDto? webp;

  Map<String, dynamic> toJson() => _$ImagesDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ImageUrlsDto {
  const ImageUrlsDto({this.imageUrl, this.smallImageUrl, this.largeImageUrl});

  factory ImageUrlsDto.fromJson(Map<String, dynamic> json) =>
      _$ImageUrlsDtoFromJson(json);

  final String? imageUrl;
  final String? smallImageUrl;
  final String? largeImageUrl;

  Map<String, dynamic> toJson() => _$ImageUrlsDtoToJson(this);
}
