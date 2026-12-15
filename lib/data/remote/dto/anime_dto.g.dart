// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anime_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnimeDto _$AnimeDtoFromJson(Map<String, dynamic> json) => AnimeDto(
      id: _parseId(json['id']),
      attributes: AnimeAttributesDto.fromJson(
          json['attributes'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AnimeDtoToJson(AnimeDto instance) => <String, dynamic>{
      'id': instance.id,
      'attributes': instance.attributes,
    };

AnimeAttributesDto _$AnimeAttributesDtoFromJson(Map<String, dynamic> json) =>
    AnimeAttributesDto(
      canonicalTitle: json['canonicalTitle'] as String?,
      titles: json['titles'] as Map<String, dynamic>?,
      synopsis: json['synopsis'] as String?,
      subtype: json['subtype'] as String?,
      episodeCount: (json['episodeCount'] as num?)?.toInt(),
      status: json['status'] as String?,
      averageRating: _parseRating(json['averageRating']),
      startDate: json['startDate'] as String?,
      posterImage: json['posterImage'] == null
          ? null
          : PosterImageDto.fromJson(
              json['posterImage'] as Map<String, dynamic>),
      nsfw: json['nsfw'] as bool?,
    );

Map<String, dynamic> _$AnimeAttributesDtoToJson(AnimeAttributesDto instance) =>
    <String, dynamic>{
      'canonicalTitle': instance.canonicalTitle,
      'titles': instance.titles,
      'synopsis': instance.synopsis,
      'subtype': instance.subtype,
      'episodeCount': instance.episodeCount,
      'status': instance.status,
      'averageRating': instance.averageRating,
      'startDate': instance.startDate,
      'posterImage': instance.posterImage,
      'nsfw': instance.nsfw,
    };

PosterImageDto _$PosterImageDtoFromJson(Map<String, dynamic> json) =>
    PosterImageDto(
      small: json['small'] as String?,
      medium: json['medium'] as String?,
      large: json['large'] as String?,
      original: json['original'] as String?,
    );

Map<String, dynamic> _$PosterImageDtoToJson(PosterImageDto instance) =>
    <String, dynamic>{
      'small': instance.small,
      'medium': instance.medium,
      'large': instance.large,
      'original': instance.original,
    };
