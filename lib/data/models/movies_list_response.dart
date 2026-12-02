import 'package:json_annotation/json_annotation.dart';

part 'movies_list_response.g.dart';

@JsonSerializable()
class MoviesListResponse {
  final String? status;
  @JsonKey(name: 'status_message')
  final String? statusMessage;
  final MoviesListData? data;

  const MoviesListResponse({
    this.status,
    this.statusMessage,
    this.data,
  });

  factory MoviesListResponse.fromJson(Map<String, dynamic> json) =>
      _$MoviesListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MoviesListResponseToJson(this);
}

@JsonSerializable()
class MoviesListData {
  @JsonKey(name: 'movie_count')
  final int? movieCount;
  final int? limit;
  @JsonKey(name: 'page_number')
  final int? pageNumber;
  final List<MovieDto>? movies;

  const MoviesListData({
    this.movieCount,
    this.limit,
    this.pageNumber,
    this.movies,
  });

  factory MoviesListData.fromJson(Map<String, dynamic> json) =>
      _$MoviesListDataFromJson(json);

  Map<String, dynamic> toJson() => _$MoviesListDataToJson(this);
}

@JsonSerializable()
class MovieDto {
  final int? id;
  final String? url;
  @JsonKey(name: 'imdb_code')
  final String? imdbCode;
  final String? title;
  @JsonKey(name: 'title_english')
  final String? titleEnglish;
  @JsonKey(name: 'title_long')
  final String? titleLong;
  final String? slug;
  final int? year;
  final double? rating;
  final int? runtime;
  final List<String>? genres;
  final String? summary;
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
  @JsonKey(name: 'medium_cover_image')
  final String? mediumCoverImage;
  @JsonKey(name: 'small_cover_image')
  final String? smallCoverImage;
  @JsonKey(name: 'date_uploaded')
  final String? dateUploaded;
  @JsonKey(name: 'date_uploaded_unix')
  final int? dateUploadedUnix;

  const MovieDto({
    this.id,
    this.url,
    this.imdbCode,
    this.title,
    this.titleEnglish,
    this.titleLong,
    this.slug,
    this.year,
    this.rating,
    this.runtime,
    this.genres,
    this.summary,
    this.descriptionFull,
    this.ytTrailerCode,
    this.backgroundImage,
    this.backgroundImageOriginal,
    this.largeCoverImage,
    this.mediumCoverImage,
    this.smallCoverImage,
    this.dateUploaded,
    this.dateUploadedUnix,
  });

  factory MovieDto.fromJson(Map<String, dynamic> json) =>
      _$MovieDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MovieDtoToJson(this);
}
