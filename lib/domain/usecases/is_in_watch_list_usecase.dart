import 'package:injectable/injectable.dart';
import 'package:movie_app/domain/repositories/movie_lists_repo.dart';

@injectable
class IsInWatchListUseCase {
  final MovieListsRepo _repo;

  IsInWatchListUseCase(this._repo);

  Future<bool> call(int movieId) => _repo.isInWatchList(movieId);
}
