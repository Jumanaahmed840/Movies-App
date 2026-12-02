import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_details_entity.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';

abstract class MoviesRepo {
  Future<ApiResult<List<MovieEntity>>> getMovies({
    int limit = 20,
    int page = 1,
    String? sortBy,
    String? orderBy,
    String? genre,
    String? query,
  });

  Future<ApiResult<MovieDetailsEntity>> getMovieDetails(int movieId);

  Future<ApiResult<List<MovieEntity>>> getMovieSuggestions(int movieId);
}
