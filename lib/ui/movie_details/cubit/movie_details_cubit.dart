import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_details_entity.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/usecases/get_movie_details_usecase.dart';
import 'package:movie_app/domain/usecases/get_movie_suggestions_usecase.dart';
import 'package:movie_app/ui/movie_details/cubit/movie_details_state.dart';

@injectable
class MovieDetailsCubit extends Cubit<MovieDetailsState> {
  final GetMovieDetailsUseCase _getMovieDetailsUseCase;
  final GetMovieSuggestionsUseCase _getMovieSuggestionsUseCase;

  MovieDetailsCubit(
    this._getMovieDetailsUseCase,
    this._getMovieSuggestionsUseCase,
  ) : super(const MovieDetailsState());

  Future<void> loadMovieDetails(int movieId) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final results = await Future.wait([
      _getMovieDetailsUseCase(movieId),
      _getMovieSuggestionsUseCase(movieId),
    ]);

    if (isClosed) return;

    final detailsResult = results[0] as ApiResult<MovieDetailsEntity>;
    final suggestionsResult = results[1] as ApiResult<List<MovieEntity>>;

    final similarMovies = switch (suggestionsResult) {
      Success<List<MovieEntity>>(:final data) => data ?? const <MovieEntity>[],
      Failure<List<MovieEntity>>() => const <MovieEntity>[],
    };

    switch (detailsResult) {
      case Success<MovieDetailsEntity>(:final data):
        emit(
          state.copyWith(
            isLoading: false,
            clearError: true,
            movieDetails: data,
            similarMovies: similarMovies,
          ),
        );
      case Failure<MovieDetailsEntity>(:final message, :final exception):
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: message ?? exception.toString(),
          ),
        );
    }
  }

  void toggleBookmark() {
    final details = state.movieDetails;
    if (details == null) return;
    emit(
      state.copyWith(
        movieDetails: details.copyWith(isBookmarked: !details.isBookmarked),
      ),
    );
  }
}
