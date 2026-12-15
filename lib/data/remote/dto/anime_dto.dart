import 'package:json_annotation/json_annotation.dart';

part 'anime_dto.g.dart';

/// One anime as returned by Kitsu (`/anime/{id}` or an item of `/anime`).
///
/// Kitsu uses the JSON:API format:
/// `{"id": "46474", "type": "anime", "attributes": {...}}`.
/// The getters below turn Kitsu's raw values into what the app shows, so
/// nothing outside the network layer knows about Kitsu's format.
@JsonSerializable()
class AnimeDto {
  const AnimeDto({required this.id, required this.attributes});

  factory AnimeDto.fromJson(Map<String, dynamic> json) =>
      _$AnimeDtoFromJson(json);

  /// Kitsu id, used as the primary key everywhere in the app. Kitsu sends
  /// it as a string ("46474"); it is converted while parsing, so a bad id
  /// becomes a parse error like any other malformed field.
  @JsonKey(fromJson: _parseId)
  final int id;
  final AnimeAttributesDto attributes;

  /// Romanized title, e.g. "Sousou no Frieren".
  String? get title => attributes.canonicalTitle ?? _title('en_jp');

  /// English title when Kitsu has one.
  String? get titleEnglish => _title('en');

  /// Best available poster URL.
  String? get imageUrl {
    final poster = attributes.posterImage;
    return poster?.large ?? poster?.medium ?? poster?.original ?? poster?.small;
  }

  String? get synopsis => attributes.synopsis;

  /// "TV", "Movie", "OVA", ... (Kitsu's `subtype`).
  String? get type {
    final subtype = attributes.subtype;
    if (subtype == null) return null;
    return _typeLabels[subtype] ?? subtype;
  }

  /// Total episodes, or null while not known.
  int? get episodes => attributes.episodeCount;

  /// "Currently Airing", "Finished Airing" or "Not yet aired".
  String? get status {
    final raw = attributes.status;
    if (raw == null) return null;
    return _statusLabels[raw] ?? raw;
  }

  /// Score out of 10, two decimals. Kitsu rates from 0 to 100.
  double? get score {
    final rating = attributes.averageRating;
    if (rating == null) return null;
    return (rating * 10).round() / 100;
  }

  /// Year the anime started airing.
  int? get year {
    final start = attributes.startDate;
    if (start == null || start.length < 4) return null;
    return int.tryParse(start.substring(0, 4));
  }

  /// Adult content is never shown.
  bool get isAdult => attributes.nsfw ?? false;

  String? _title(String language) {
    final value = attributes.titles?[language];
    return value is String && value.isNotEmpty ? value : null;
  }

  static const _typeLabels = {
    'TV': 'TV',
    'movie': 'Movie',
    'OVA': 'OVA',
    'ONA': 'ONA',
    'special': 'Special',
    'music': 'Music',
  };

  static const _statusLabels = {
    'current': 'Currently Airing',
    'finished': 'Finished Airing',
    'upcoming': 'Not yet aired',
    'unreleased': 'Not yet aired',
    'tba': 'Not yet aired',
  };

  Map<String, dynamic> toJson() => _$AnimeDtoToJson(this);
}

/// The `attributes` object of a Kitsu anime. Everything is nullable
/// because Kitsu leaves many fields empty for upcoming shows.
@JsonSerializable()
class AnimeAttributesDto {
  const AnimeAttributesDto({
    this.canonicalTitle,
    this.titles,
    this.synopsis,
    this.subtype,
    this.episodeCount,
    this.status,
    this.averageRating,
    this.startDate,
    this.posterImage,
    this.nsfw,
  });

  factory AnimeAttributesDto.fromJson(Map<String, dynamic> json) =>
      _$AnimeAttributesDtoFromJson(json);

  final String? canonicalTitle;

  /// Titles by language code: `en`, `en_jp`, `ja_jp`, ...
  final Map<String, dynamic>? titles;
  final String? synopsis;
  final String? subtype;
  final int? episodeCount;

  /// `current`, `finished`, `upcoming`, `unreleased` or `tba`.
  final String? status;

  /// 0–100. Kitsu sends it as a string ("88.87").
  @JsonKey(fromJson: _parseRating)
  final double? averageRating;

  /// "2023-09-29".
  final String? startDate;
  final PosterImageDto? posterImage;
  final bool? nsfw;

  Map<String, dynamic> toJson() => _$AnimeAttributesDtoToJson(this);
}

@JsonSerializable()
class PosterImageDto {
  const PosterImageDto({
    this.small,
    this.medium,
    this.large,
    this.original,
  });

  factory PosterImageDto.fromJson(Map<String, dynamic> json) =>
      _$PosterImageDtoFromJson(json);

  final String? small;
  final String? medium;
  final String? large;
  final String? original;

  Map<String, dynamic> toJson() => _$PosterImageDtoToJson(this);
}

int _parseId(Object? value) => switch (value) {
      int id => id,
      String text => int.parse(text),
      _ => throw FormatException('Bad anime id: $value'),
    };

double? _parseRating(Object? value) => switch (value) {
      null => null,
      num n => n.toDouble(),
      String text => double.tryParse(text),
      _ => throw FormatException('Bad rating: $value'),
    };
