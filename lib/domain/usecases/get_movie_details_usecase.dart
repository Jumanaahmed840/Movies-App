import 'package:injectable/injectable.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_details_entity.dart';
import 'package:movie_app/domain/repositories/movies_repo.dart';

@injectable
class GetMovieDetailsUseCase {
  final MoviesRepo _repo;

  GetMovieDetailsUseCase(this._repo);

  Future<ApiResult<MovieDetailsEntity>> call(int movieId) {
    return _repo.getMovieDetails(movieId);
  }
}
