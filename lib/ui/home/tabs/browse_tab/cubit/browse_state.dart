import 'package:flutter/foundation.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';

class BrowseState {
  final String selectedGenre;
  final bool isLoading;
  final String? errorMessage;
  final List<MovieEntity> movies;

  const BrowseState({
    required this.selectedGenre,
    this.isLoading = false,
    this.errorMessage,
    this.movies = const [],
  });

  BrowseState copyWith({
    String? selectedGenre,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    List<MovieEntity>? movies,
  }) {
    return BrowseState(
      selectedGenre: selectedGenre ?? this.selectedGenre,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      movies: movies ?? this.movies,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BrowseState &&
        other.selectedGenre == selectedGenre &&
        other.isLoading == isLoading &&
        other.errorMessage == errorMessage &&
        listEquals(other.movies, movies);
  }

  @override
  int get hashCode => Object.hash(
        selectedGenre,
        isLoading,
        errorMessage,
        Object.hashAll(movies),
      );
}
