// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anime_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnimeDto _$AnimeDtoFromJson(Map<String, dynamic> json) => AnimeDto(
      malId: (json['mal_id'] as num).toInt(),
      title: json['title'] as String?,
      titleEnglish: json['title_english'] as String?,
      images: json['images'] == null
          ? null
          : ImagesDto.fromJson(json['images'] as Map<String, dynamic>),
      synopsis: json['synopsis'] as String?,
      type: json['type'] as String?,
      episodes: (json['episodes'] as num?)?.toInt(),
      status: json['status'] as String?,
      airing: json['airing'] as bool?,
      score: (json['score'] as num?)?.toDouble(),
      year: (json['year'] as num?)?.toInt(),
    );

Map<String, dynamic> _$AnimeDtoToJson(AnimeDto instance) => <String, dynamic>{
      'mal_id': instance.malId,
      'title': instance.title,
      'title_english': instance.titleEnglish,
      'images': instance.images,
      'synopsis': instance.synopsis,
      'type': instance.type,
      'episodes': instance.episodes,
      'status': instance.status,
      'airing': instance.airing,
      'score': instance.score,
      'year': instance.year,
    };

ImagesDto _$ImagesDtoFromJson(Map<String, dynamic> json) => ImagesDto(
      jpg: json['jpg'] == null
          ? null
          : ImageUrlsDto.fromJson(json['jpg'] as Map<String, dynamic>),
      webp: json['webp'] == null
          ? null
          : ImageUrlsDto.fromJson(json['webp'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ImagesDtoToJson(ImagesDto instance) => <String, dynamic>{
      'jpg': instance.jpg,
      'webp': instance.webp,
    };

ImageUrlsDto _$ImageUrlsDtoFromJson(Map<String, dynamic> json) => ImageUrlsDto(
      imageUrl: json['image_url'] as String?,
      smallImageUrl: json['small_image_url'] as String?,
      largeImageUrl: json['large_image_url'] as String?,
    );

Map<String, dynamic> _$ImageUrlsDtoToJson(ImageUrlsDto instance) =>
    <String, dynamic>{
      'image_url': instance.imageUrl,
      'small_image_url': instance.smallImageUrl,
      'large_image_url': instance.largeImageUrl,
    };
