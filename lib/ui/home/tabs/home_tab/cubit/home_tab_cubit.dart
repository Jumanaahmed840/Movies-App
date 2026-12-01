import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movie_app/core/constants/movie_genres.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/usecases/get_available_movies_usecase.dart';
import 'package:movie_app/domain/usecases/get_movies_by_genre_usecase.dart';
import 'package:movie_app/ui/home/tabs/home_tab/cubit/home_tab_states.dart';

@injectable
class HomeTabCubit extends Cubit<HomeTabState> {
  static const int _genreBatchSize = 6;
  static const int _moviesPerGenre = 20;

  final GetAvailableMoviesUseCase _getAvailableMoviesUseCase;
  final GetMoviesByGenreUseCase _getMoviesByGenreUseCase;
  final Random _random = Random();

  int _loadGeneration = 0;

  HomeTabCubit(
    this._getAvailableMoviesUseCase,
    this._getMoviesByGenreUseCase,
  ) : super(const HomeTabState());

  void changeCarouselIndex(int index) {
    if (state.currentCarouselIndex == index) return;
    emit(state.copyWith(currentCarouselIndex: index));
  }

  Future<void> loadHomeMovies() async {
    final generation = ++_loadGeneration;
    final previousFirstGenre = state.genreSections.isNotEmpty
        ? state.genreSections.first.genre
        : null;

    emit(
      state.copyWith(
        isLoading: true,
        isLoadingMoreGenres: false,
        clearError: true,
      ),
    );

    final shuffledGenres = List<String>.from(MovieGenres.all)..shuffle(_random);
    if (previousFirstGenre != null &&
        shuffledGenres.length > 1 &&
        shuffledGenres.first == previousFirstGenre) {
      final swapIndex = 1 + _random.nextInt(shuffledGenres.length - 1);
      final temp = shuffledGenres[0];
      shuffledGenres[0] = shuffledGenres[swapIndex];
      shuffledGenres[swapIndex] = temp;
    }

    final firstBatchGenres = shuffledGenres.take(_genreBatchSize).toList();
    final remainingGenres = shuffledGenres.skip(_genreBatchSize).toList();

    final availableFuture = _getAvailableMoviesUseCase(limit: 20);
    final firstBatchFuture = _fetchGenreBatch(firstBatchGenres);

    final availableResult = await availableFuture;
    final firstBatchSections = await firstBatchFuture;

    if (isClosed || generation != _loadGeneration) return;

    String? errorMessage;
    List<MovieEntity> availableMovies = state.availableMovies;

    switch (availableResult) {
      case Success<List<MovieEntity>>(:final data):
        availableMovies = data ?? const [];
      case Failure<List<MovieEntity>>(:final message, :final exception):
        errorMessage = message ?? exception.message ?? 'Failed to load movies';
    }

    final nextIndex = availableMovies.isEmpty
        ? 0
        : state.currentCarouselIndex.clamp(0, availableMovies.length - 1);

    final accumulatedSections = List<GenreMoviesData>.from(firstBatchSections);

    emit(
      state.copyWith(
        isLoading: false,
        isLoadingMoreGenres: remainingGenres.isNotEmpty,
        errorMessage: errorMessage,
        availableMovies: availableMovies,
        genreSections: List.unmodifiable(accumulatedSections),
        currentCarouselIndex: nextIndex,
      ),
    );

    for (var i = 0; i < remainingGenres.length; i += _genreBatchSize) {
      if (isClosed || generation != _loadGeneration) return;

      final chunk = remainingGenres.skip(i).take(_genreBatchSize).toList();
      final batchSections = await _fetchGenreBatch(chunk);

      if (isClosed || generation != _loadGeneration) return;

      accumulatedSections.addAll(batchSections);
      final hasMore = i + _genreBatchSize < remainingGenres.length;

      emit(
        state.copyWith(
          isLoadingMoreGenres: hasMore,
          genreSections: List.unmodifiable(accumulatedSections),
        ),
      );
    }
  }

  Future<List<GenreMoviesData>> _fetchGenreBatch(List<String> genres) async {
    final results = await Future.wait(
      genres.map(
        (genre) => _getMoviesByGenreUseCase(
          genre: genre,
          limit: _moviesPerGenre,
        ),
      ),
    );

    final sections = <GenreMoviesData>[];
    for (var i = 0; i < genres.length; i++) {
      final result = results[i];
      if (result case Success<List<MovieEntity>>(:final data)) {
        final movies = data ?? const [];
        if (movies.isNotEmpty) {
          sections.add(
            GenreMoviesData(
              genre: genres[i],
              movies: movies,
            ),
          );
        }
      }
    }
    return sections;
  }
}
