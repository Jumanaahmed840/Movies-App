import 'package:injectable/injectable.dart';
import 'package:movie_app/domain/repositories/movie_lists_repo.dart';

@injectable
class InitMovieListsUseCase {
  final MovieListsRepo _repo;

  InitMovieListsUseCase(this._repo);

  Future<void> call() => _repo.init();
}
