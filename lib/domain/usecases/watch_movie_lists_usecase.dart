import 'package:injectable/injectable.dart';
import 'package:movie_app/domain/entities/movie_lists_entity.dart';
import 'package:movie_app/domain/repositories/movie_lists_repo.dart';

@injectable
class WatchMovieListsUseCase {
  final MovieListsRepo _repo;

  WatchMovieListsUseCase(this._repo);

  MovieListsEntity get currentLists => _repo.currentLists;

  Stream<MovieListsEntity> call() => _repo.listsStream;
}
