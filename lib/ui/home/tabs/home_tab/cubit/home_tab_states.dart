import 'package:flutter/foundation.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';

class GenreMoviesData {
  final String genre;
  final List<MovieEntity> movies;

  const GenreMoviesData({
    required this.genre,
    required this.movies,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GenreMoviesData &&
        other.genre == genre &&
        listEquals(other.movies, movies);
  }

  @override
  int get hashCode => Object.hash(genre, Object.hashAll(movies));
}

class HomeTabState {
  final bool isLoading;
  final bool isLoadingMoreGenres;
  final String? errorMessage;
  final List<MovieEntity> availableMovies;
  final List<GenreMoviesData> genreSections;
  final int currentCarouselIndex;

  const HomeTabState({
    this.isLoading = false,
    this.isLoadingMoreGenres = false,
    this.errorMessage,
    this.availableMovies = const [],
    this.genreSections = const [],
    this.currentCarouselIndex = 0,
  });

  MovieEntity? get currentFeaturedMovie {
    if (availableMovies.isEmpty) return null;
    final safeIndex = currentCarouselIndex.clamp(0, availableMovies.length - 1);
    return availableMovies[safeIndex];
  }

  HomeTabState copyWith({
    bool? isLoading,
    bool? isLoadingMoreGenres,
    String? errorMessage,
    bool clearError = false,
    List<MovieEntity>? availableMovies,
    List<GenreMoviesData>? genreSections,
    int? currentCarouselIndex,
  }) {
    return HomeTabState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMoreGenres: isLoadingMoreGenres ?? this.isLoadingMoreGenres,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      availableMovies: availableMovies ?? this.availableMovies,
      genreSections: genreSections ?? this.genreSections,
      currentCarouselIndex: currentCarouselIndex ?? this.currentCarouselIndex,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeTabState &&
        other.isLoading == isLoading &&
        other.isLoadingMoreGenres == isLoadingMoreGenres &&
        other.errorMessage == errorMessage &&
        listEquals(other.availableMovies, availableMovies) &&
        listEquals(other.genreSections, genreSections) &&
        other.currentCarouselIndex == currentCarouselIndex;
  }

  @override
  int get hashCode => Object.hash(
        isLoading,
        isLoadingMoreGenres,
        errorMessage,
        Object.hashAll(availableMovies),
        Object.hashAll(genreSections),
        currentCarouselIndex,
      );
}
