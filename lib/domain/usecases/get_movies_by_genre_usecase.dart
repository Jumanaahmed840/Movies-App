import 'package:injectable/injectable.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/repositories/movies_repo.dart';

@injectable
class GetMoviesByGenreUseCase {
  final MoviesRepo _repo;

  GetMoviesByGenreUseCase(this._repo);

  Future<ApiResult<List<MovieEntity>>> call({
    required String genre,
    int limit = 20,
    int page = 1,
  }) {
    return _repo.getMovies(
      genre: genre,
      sortBy: 'rating',
      orderBy: 'desc',
      limit: limit,
      page: page,
    );
  }
}
