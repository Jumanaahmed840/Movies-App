import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/entities/movie_lists_entity.dart';

abstract class MovieListsRepo {
  MovieListsEntity get currentLists;

  Stream<MovieListsEntity> get listsStream;

  Future<void> init();

  Future<bool> isInWatchList(int movieId);

  Future<bool> toggleWatchList(MovieEntity movie);

  Future<void> addToHistory(MovieEntity movie);
}
