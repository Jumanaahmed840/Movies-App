import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movie_app/core/constants/movie_genres.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/usecases/get_movies_by_genre_usecase.dart';
import 'package:movie_app/ui/home/tabs/browse_tab/cubit/browse_state.dart';

@injectable
class BrowseCubit extends Cubit<BrowseState> {
  static const int _moviesLimit = 20;

  final GetMoviesByGenreUseCase _getMoviesByGenreUseCase;
  final Map<String, List<MovieEntity>> _genreCache = {};
  int _loadGeneration = 0;

  BrowseCubit(this._getMoviesByGenreUseCase)
      : super(BrowseState(selectedGenre: MovieGenres.all.first));

  Future<void> selectGenre(String genre, {bool forceRefresh = false}) async {
    final generation = ++_loadGeneration;
    final cachedMovies = _genreCache[genre];

    if (!forceRefresh && cachedMovies != null) {
      emit(
        state.copyWith(
          selectedGenre: genre,
          isLoading: false,
          clearError: true,
          movies: cachedMovies,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        selectedGenre: genre,
        isLoading: true,
        clearError: true,
        movies: cachedMovies ?? const [],
      ),
    );

    final result = await _getMoviesByGenreUseCase(
      genre: genre,
      limit: _moviesLimit,
    );

    if (isClosed || generation != _loadGeneration) return;

    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        final movies = data ?? const [];
        _genreCache[genre] = movies;
        emit(
          state.copyWith(
            isLoading: false,
            clearError: true,
            movies: movies,
          ),
        );
      case Failure<List<MovieEntity>>(:final message, :final exception):
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage:
                message ?? exception.message ?? 'Failed to load movies',
          ),
        );
    }
  }

  Future<void> refreshCurrentGenre() {
    return selectGenre(state.selectedGenre, forceRefresh: true);
  }
}
