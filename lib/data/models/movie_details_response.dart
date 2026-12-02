import 'package:json_annotation/json_annotation.dart';

part 'movie_details_response.g.dart';

@JsonSerializable()
class MovieDetailsResponse {
  final String? status;
  @JsonKey(name: 'status_message')
  final String? statusMessage;
  final MovieDetailsData? data;

  const MovieDetailsResponse({
    this.status,
    this.statusMessage,
    this.data,
  });

  factory MovieDetailsResponse.fromJson(Map<String, dynamic> json) =>
      _$MovieDetailsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MovieDetailsResponseToJson(this);
}

@JsonSerializable()
class MovieDetailsData {
  final MovieDetailsDto? movie;

  const MovieDetailsData({this.movie});

  factory MovieDetailsData.fromJson(Map<String, dynamic> json) =>
      _$MovieDetailsDataFromJson(json);

  Map<String, dynamic> toJson() => _$MovieDetailsDataToJson(this);
}

@JsonSerializable()
class MovieDetailsDto {
  final int? id;
  final String? url;
  @JsonKey(name: 'imdb_code')
  final String? imdbCode;
  final String? title;
  @JsonKey(name: 'title_english')
  final String? titleEnglish;
  @JsonKey(name: 'title_long')
  final String? titleLong;
  final int? year;
  final double? rating;
  final int? runtime;
  final List<String>? genres;
  @JsonKey(name: 'like_count')
  final int? likeCount;
  @JsonKey(name: 'description_intro')
  final String? descriptionIntro;
  @JsonKey(name: 'description_full')
  final String? descriptionFull;
  @JsonKey(name: 'yt_trailer_code')
  final String? ytTrailerCode;
  @JsonKey(name: 'background_image')
  final String? backgroundImage;
  @JsonKey(name: 'background_image_original')
  final String? backgroundImageOriginal;
  @JsonKey(name: 'large_cover_image')
  final String? largeCoverImage;
  @JsonKey(name: 'large_screenshot_image1')
  final String? largeScreenshotImage1;
  @JsonKey(name: 'large_screenshot_image2')
  final String? largeScreenshotImage2;
  @JsonKey(name: 'large_screenshot_image3')
  final String? largeScreenshotImage3;
  final List<CastDto>? cast;

  const MovieDetailsDto({
    this.id,
    this.url,
    this.imdbCode,
    this.title,
    this.titleEnglish,
    this.titleLong,
    this.year,
    this.rating,
    this.runtime,
    this.genres,
    this.likeCount,
    this.descriptionIntro,
    this.descriptionFull,
    this.ytTrailerCode,
    this.backgroundImage,
    this.backgroundImageOriginal,
    this.largeCoverImage,
    this.largeScreenshotImage1,
    this.largeScreenshotImage2,
    this.largeScreenshotImage3,
    this.cast,
  });

  factory MovieDetailsDto.fromJson(Map<String, dynamic> json) =>
      _$MovieDetailsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MovieDetailsDtoToJson(this);
}

@JsonSerializable()
class CastDto {
  final String? name;
  @JsonKey(name: 'character_name')
  final String? characterName;
  @JsonKey(name: 'url_small_image')
  final String? urlSmallImage;
  @JsonKey(name: 'imdb_code')
  final String? imdbCode;

  const CastDto({
    this.name,
    this.characterName,
    this.urlSmallImage,
    this.imdbCode,
  });

  factory CastDto.fromJson(Map<String, dynamic> json) =>
      _$CastDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CastDtoToJson(this);
}
