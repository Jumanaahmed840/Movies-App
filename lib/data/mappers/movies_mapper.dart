import 'package:injectable/injectable.dart';
import 'package:movie_app/data/models/movie_details_response.dart';
import 'package:movie_app/data/models/movies_list_response.dart';
import 'package:movie_app/domain/entities/movie_details_entity.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';

@injectable
class MoviesMapper {
  MovieEntity toMovieEntity(MovieDto dto) {
    final poster = _resolvePoster(
      dto.largeCoverImage,
      dto.mediumCoverImage,
      dto.smallCoverImage,
    );
    final dateAdded = dto.dateUploaded ?? '';
    final parsedTimestamp = dateAdded.isNotEmpty
        ? (DateTime.tryParse(dateAdded)?.millisecondsSinceEpoch ?? 0) ~/ 1000
        : 0;
    return MovieEntity(
      id: dto.id ?? 0,
      title: dto.title ?? '',
      posterImage: poster,
      backdropImage: _resolveBackdrop(
        dto.backgroundImageOriginal,
        dto.backgroundImage,
        poster,
      ),
      rating: dto.rating ?? 0.0,
      genres: dto.genres ?? const [],
      dateAdded: dateAdded,
      dateAddedUnix: dto.dateUploadedUnix ?? parsedTimestamp,
    );
  }

  List<MovieEntity> toMovieEntities(List<MovieDto> dtos) {
    return dtos.map(toMovieEntity).toList();
  }

  MovieDetailsEntity toMovieDetailsEntity(MovieDetailsDto dto) {
    final poster = dto.largeCoverImage ?? '';
    final screenshots = <String>[
      dto.largeScreenshotImage1 ?? '',
      dto.largeScreenshotImage2 ?? '',
      dto.largeScreenshotImage3 ?? '',
    ].where((url) => url.isNotEmpty).toList();

    final description = (dto.descriptionFull?.isNotEmpty ?? false)
        ? dto.descriptionFull!
        : (dto.descriptionIntro ?? '');

    final cast = (dto.cast ?? const [])
        .map(
          (c) => CastEntity(
            name: c.name ?? '',
            characterName: c.characterName ?? '',
            imageUrl: c.urlSmallImage ?? '',
          ),
        )
        .toList();

    return MovieDetailsEntity(
      id: dto.id ?? 0,
      title: dto.title ?? '',
      year: dto.year ?? 0,
      posterImage: poster,
      backdropImage: _resolveBackdrop(
        dto.backgroundImageOriginal,
        dto.backgroundImage,
        poster,
      ),
      rating: dto.rating ?? 0.0,
      likesCount: dto.likeCount ?? 0,
      runtime: dto.runtime ?? 0,
      screenshots: screenshots,
      watchUrl: dto.url ?? '',
      ytTrailerCode: dto.ytTrailerCode ?? '',
      description: description,
      genres: dto.genres ?? const [],
      cast: cast,
    );
  }

  String _resolvePoster(
    String? large,
    String? medium,
    String? small,
  ) {
    if (large != null && large.isNotEmpty) return large;
    if (medium != null && medium.isNotEmpty) return medium;
    if (small != null && small.isNotEmpty) return small;
    return '';
  }

  String _resolveBackdrop(
    String? original,
    String? background,
    String fallback,
  ) {
    if (original != null && original.isNotEmpty) return original;
    if (background != null && background.isNotEmpty) return background;
    return fallback;
  }
}
