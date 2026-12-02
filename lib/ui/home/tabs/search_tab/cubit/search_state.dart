import 'package:movie_app/domain/entities/movie_entity.dart';

abstract class SearchState {}

class SearchInitialState extends SearchState {}

class SearchLoadingState extends SearchState {}

class SearchErrorState extends SearchState {
  final String errorMessage;
  SearchErrorState(this.errorMessage);
}

class SearchSuccessState extends SearchState {
  final List<MovieEntity> moviesList;
  SearchSuccessState(this.moviesList);
}
