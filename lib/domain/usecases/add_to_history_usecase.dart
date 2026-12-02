import 'package:injectable/injectable.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/repositories/movie_lists_repo.dart';

@injectable
class AddToHistoryUseCase {
  final MovieListsRepo _repo;

  AddToHistoryUseCase(this._repo);

  Future<void> call(MovieEntity movie) => _repo.addToHistory(movie);
}
