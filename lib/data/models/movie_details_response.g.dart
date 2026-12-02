// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_details_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovieDetailsResponse _$MovieDetailsResponseFromJson(
  Map<String, dynamic> json,
) => MovieDetailsResponse(
  status: json['status'] as String?,
  statusMessage: json['status_message'] as String?,
  data: json['data'] == null
      ? null
      : MovieDetailsData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MovieDetailsResponseToJson(
  MovieDetailsResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'status_message': instance.statusMessage,
  'data': instance.data,
};

MovieDetailsData _$MovieDetailsDataFromJson(Map<String, dynamic> json) =>
    MovieDetailsData(
      movie: json['movie'] == null
          ? null
          : MovieDetailsDto.fromJson(json['movie'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MovieDetailsDataToJson(MovieDetailsData instance) =>
    <String, dynamic>{'movie': instance.movie};

MovieDetailsDto _$MovieDetailsDtoFromJson(Map<String, dynamic> json) =>
    MovieDetailsDto(
      id: (json['id'] as num?)?.toInt(),
      url: json['url'] as String?,
      imdbCode: json['imdb_code'] as String?,
      title: json['title'] as String?,
      titleEnglish: json['title_english'] as String?,
      titleLong: json['title_long'] as String?,
      year: (json['year'] as num?)?.toInt(),
      rating: (json['rating'] as num?)?.toDouble(),
      runtime: (json['runtime'] as num?)?.toInt(),
      genres: (json['genres'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      likeCount: (json['like_count'] as num?)?.toInt(),
      descriptionIntro: json['description_intro'] as String?,
      descriptionFull: json['description_full'] as String?,
      ytTrailerCode: json['yt_trailer_code'] as String?,
      backgroundImage: json['background_image'] as String?,
      backgroundImageOriginal: json['background_image_original'] as String?,
      largeCoverImage: json['large_cover_image'] as String?,
      largeScreenshotImage1: json['large_screenshot_image1'] as String?,
      largeScreenshotImage2: json['large_screenshot_image2'] as String?,
      largeScreenshotImage3: json['large_screenshot_image3'] as String?,
      cast: (json['cast'] as List<dynamic>?)
          ?.map((e) => CastDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MovieDetailsDtoToJson(MovieDetailsDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'url': instance.url,
      'imdb_code': instance.imdbCode,
      'title': instance.title,
      'title_english': instance.titleEnglish,
      'title_long': instance.titleLong,
      'year': instance.year,
      'rating': instance.rating,
      'runtime': instance.runtime,
      'genres': instance.genres,
      'like_count': instance.likeCount,
      'description_intro': instance.descriptionIntro,
      'description_full': instance.descriptionFull,
      'yt_trailer_code': instance.ytTrailerCode,
      'background_image': instance.backgroundImage,
      'background_image_original': instance.backgroundImageOriginal,
      'large_cover_image': instance.largeCoverImage,
      'large_screenshot_image1': instance.largeScreenshotImage1,
      'large_screenshot_image2': instance.largeScreenshotImage2,
      'large_screenshot_image3': instance.largeScreenshotImage3,
      'cast': instance.cast,
    };

CastDto _$CastDtoFromJson(Map<String, dynamic> json) => CastDto(
  name: json['name'] as String?,
  characterName: json['character_name'] as String?,
  urlSmallImage: json['url_small_image'] as String?,
  imdbCode: json['imdb_code'] as String?,
);

Map<String, dynamic> _$CastDtoToJson(CastDto instance) => <String, dynamic>{
  'name': instance.name,
  'character_name': instance.characterName,
  'url_small_image': instance.urlSmallImage,
  'imdb_code': instance.imdbCode,
};
