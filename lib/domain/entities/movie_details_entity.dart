import 'package:movie_app/domain/entities/movie_entity.dart';
class CastEntity {
  final String name;
  final String characterName;
  final String imageUrl;

  const CastEntity({
    required this.name,
    required this.characterName,
    required this.imageUrl,
  });
}

class MovieDetailsEntity {
  final int id;
  final String title;
  final int year;
  final String posterImage;
  final String backdropImage;
  final double rating;
  final int likesCount;
  final int runtime;
  final List<String> screenshots;
  final String watchUrl;
  final String ytTrailerCode;
  final String description;
  final List<String> genres;
  final List<CastEntity> cast;
  final bool isBookmarked;

  const MovieDetailsEntity({
    required this.id,
    required this.title,
    required this.year,
    required this.posterImage,
    required this.backdropImage,
    required this.rating,
    required this.likesCount,
    required this.runtime,
    required this.screenshots,
    required this.watchUrl,
    required this.ytTrailerCode,
    required this.description,
    required this.genres,
    this.cast = const [],
    this.isBookmarked = false,
  });

  MovieDetailsEntity copyWith({
    int? id,
    String? title,
    int? year,
    String? posterImage,
    String? backdropImage,
    double? rating,
    int? likesCount,
    int? runtime,
    List<String>? screenshots,
    String? watchUrl,
    String? ytTrailerCode,
    String? description,
    List<String>? genres,
    List<CastEntity>? cast,
    bool? isBookmarked,
  }) {
    return MovieDetailsEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      year: year ?? this.year,
      posterImage: posterImage ?? this.posterImage,
      backdropImage: backdropImage ?? this.backdropImage,
      rating: rating ?? this.rating,
      likesCount: likesCount ?? this.likesCount,
      runtime: runtime ?? this.runtime,
      screenshots: screenshots ?? this.screenshots,
      watchUrl: watchUrl ?? this.watchUrl,
      ytTrailerCode: ytTrailerCode ?? this.ytTrailerCode,
      description: description ?? this.description,
      genres: genres ?? this.genres,
      cast: cast ?? this.cast,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
  MovieEntity toMovieEntity() {
    return MovieEntity(id: id, title: title, posterImage: posterImage, backdropImage: backdropImage, rating: rating, genres: genres,);
  }
}
