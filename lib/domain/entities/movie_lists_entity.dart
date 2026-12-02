import 'package:movie_app/domain/entities/movie_entity.dart';

class MovieListsEntity {
  final List<MovieEntity> watchList;
  final List<MovieEntity> history;

  const MovieListsEntity({
    this.watchList = const [],
    this.history = const [],
  });
}
