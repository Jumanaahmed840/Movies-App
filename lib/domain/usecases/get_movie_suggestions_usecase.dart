import 'package:injectable/injectable.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/repositories/movies_repo.dart';

@injectable
class GetMovieSuggestionsUseCase {
  final MoviesRepo _repo;

  GetMovieSuggestionsUseCase(this._repo);

  Future<ApiResult<List<MovieEntity>>> call(int movieId) {
    return _repo.getMovieSuggestions(movieId);
  }
}
