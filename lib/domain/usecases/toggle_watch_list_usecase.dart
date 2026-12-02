import 'package:injectable/injectable.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/repositories/movie_lists_repo.dart';

@injectable
class ToggleWatchListUseCase {
  final MovieListsRepo _repo;

  ToggleWatchListUseCase(this._repo);

  Future<bool> call(MovieEntity movie) => _repo.toggleWatchList(movie);
}
