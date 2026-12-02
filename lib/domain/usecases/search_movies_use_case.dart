import 'package:injectable/injectable.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/repositories/movies_repo.dart';

@injectable
class SearchMoviesUseCase {
  final MoviesRepo _repo;

  SearchMoviesUseCase(this._repo);

  Future<ApiResult<List<MovieEntity>>> call({
    required String query,
    int limit = 20,
    int page = 1,
  }) {
    return _repo.getMovies(
      query: query,
      limit: limit,
      page: page,
    );
  }
}
