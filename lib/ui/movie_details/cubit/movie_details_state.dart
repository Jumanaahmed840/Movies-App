import 'package:movie_app/domain/entities/movie_details_entity.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';

class MovieDetailsState {
  final bool isLoading;
  final String? errorMessage;
  final MovieDetailsEntity? movieDetails;
  final List<MovieEntity> similarMovies;

  const MovieDetailsState({
    this.isLoading = false,
    this.errorMessage,
    this.movieDetails,
    this.similarMovies = const [],
  });

  MovieDetailsState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    MovieDetailsEntity? movieDetails,
    List<MovieEntity>? similarMovies,
  }) {
    return MovieDetailsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      movieDetails: movieDetails ?? this.movieDetails,
      similarMovies: similarMovies ?? this.similarMovies,
    );
  }
}
