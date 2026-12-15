import 'package:json_annotation/json_annotation.dart';

import 'anime_dto.dart';

part 'responses.g.dart';

/// Wrapper for list endpoints: `{ "data": [...], "meta": {...}, "links": {...} }`.
/// Only `data` is used: the app shows the first page.
@JsonSerializable()
class AnimeListResponse {
  const AnimeListResponse({required this.data});

  factory AnimeListResponse.fromJson(Map<String, dynamic> json) =>
      _$AnimeListResponseFromJson(json);

  final List<AnimeDto> data;

  Map<String, dynamic> toJson() => _$AnimeListResponseToJson(this);
}

/// Wrapper for single-item endpoints: `{ "data": {...} }`.
@JsonSerializable()
class AnimeResponse {
  const AnimeResponse({required this.data});

  factory AnimeResponse.fromJson(Map<String, dynamic> json) =>
      _$AnimeResponseFromJson(json);

  final AnimeDto data;

  Map<String, dynamic> toJson() => _$AnimeResponseToJson(this);
}
