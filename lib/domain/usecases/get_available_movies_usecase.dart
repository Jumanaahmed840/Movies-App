import 'package:injectable/injectable.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/repositories/movies_repo.dart';

@injectable
class GetAvailableMoviesUseCase {
  final MoviesRepo _repo;

  GetAvailableMoviesUseCase(this._repo);

  Future<ApiResult<List<MovieEntity>>> call({
    int limit = 20,
    int page = 1,
  }) async {
    final result = await _repo.getMovies(
      limit: limit,
      page: page,
      sortBy: 'date_added',
      orderBy: 'desc',
    );

    if (result case Success<List<MovieEntity>>(:final data)) {
      final sorted = List<MovieEntity>.from(data ?? const [])
        ..sort((a, b) {
          final byDate = b.dateAddedUnix.compareTo(a.dateAddedUnix);
          if (byDate != 0) return byDate;
          return b.id.compareTo(a.id);
        });
      return Success(sorted);
    }
    return result;
  }
}
