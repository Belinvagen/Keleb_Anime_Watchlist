import 'package:json_annotation/json_annotation.dart';

import 'anime_dto.dart';

part 'responses.g.dart';

/// Wrapper for list endpoints: `{ "data": [...], "pagination": {...} }`.
@JsonSerializable(fieldRename: FieldRename.snake)
class AnimeListResponse {
  const AnimeListResponse({required this.data, this.pagination});

  factory AnimeListResponse.fromJson(Map<String, dynamic> json) =>
      _$AnimeListResponseFromJson(json);

  final List<AnimeDto> data;
  final PaginationDto? pagination;

  Map<String, dynamic> toJson() => _$AnimeListResponseToJson(this);
}

/// Wrapper for single-item endpoints: `{ "data": {...} }`.
@JsonSerializable(fieldRename: FieldRename.snake)
class AnimeResponse {
  const AnimeResponse({required this.data});

  factory AnimeResponse.fromJson(Map<String, dynamic> json) =>
      _$AnimeResponseFromJson(json);

  final AnimeDto data;

  Map<String, dynamic> toJson() => _$AnimeResponseToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class PaginationDto {
  const PaginationDto({
    this.lastVisiblePage,
    this.hasNextPage = false,
    this.currentPage,
  });

  factory PaginationDto.fromJson(Map<String, dynamic> json) =>
      _$PaginationDtoFromJson(json);

  final int? lastVisiblePage;
  final bool hasNextPage;
  final int? currentPage;

  Map<String, dynamic> toJson() => _$PaginationDtoToJson(this);
}
