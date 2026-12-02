import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_details_entity.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/usecases/add_to_history_usecase.dart';
import 'package:movie_app/domain/usecases/get_movie_details_usecase.dart';
import 'package:movie_app/domain/usecases/get_movie_suggestions_usecase.dart';
import 'package:movie_app/domain/usecases/is_in_watch_list_usecase.dart';
import 'package:movie_app/domain/usecases/toggle_watch_list_usecase.dart';
import 'package:movie_app/ui/movie_details/cubit/movie_details_state.dart';

@injectable
class MovieDetailsCubit extends Cubit<MovieDetailsState> {
  final GetMovieDetailsUseCase _getMovieDetailsUseCase;
  final GetMovieSuggestionsUseCase _getMovieSuggestionsUseCase;
  final IsInWatchListUseCase _isInWatchListUseCase;
  final ToggleWatchListUseCase _toggleWatchListUseCase;
  final AddToHistoryUseCase _addToHistoryUseCase;

  MovieDetailsCubit(
    this._getMovieDetailsUseCase,
    this._getMovieSuggestionsUseCase,
    this._isInWatchListUseCase,
    this._toggleWatchListUseCase,
    this._addToHistoryUseCase,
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
        MovieDetailsEntity? resolvedDetails = data;
        if (data != null) {
          final isBookmarked = await _isInWatchListUseCase(data.id);
          await _addToHistoryUseCase(data.toMovieEntity());
          if (isClosed) return;
          resolvedDetails = data.copyWith(isBookmarked: isBookmarked);
        }
        emit(
          state.copyWith(
            isLoading: false,
            clearError: true,
            movieDetails: resolvedDetails,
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

  Future<void> toggleBookmark() async {
    final details = state.movieDetails;
    if (details == null) return;
    final isBookmarked = await _toggleWatchListUseCase(details.toMovieEntity());
    if (isClosed) return;
    emit(
      state.copyWith(
        movieDetails: details.copyWith(isBookmarked: isBookmarked),
      ),
    );
  }

  Future<void> recordHistory() async {
    final details = state.movieDetails;
    if (details == null) return;
    await _addToHistoryUseCase(details.toMovieEntity());
  }
}
