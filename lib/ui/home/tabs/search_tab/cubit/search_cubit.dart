import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/usecases/search_movies_use_case.dart';
import 'package:movie_app/ui/home/tabs/search_tab/cubit/search_state.dart';

@injectable
class SearchCubit extends Cubit<SearchState> {
  final SearchMoviesUseCase _searchMoviesUseCase;
  int _searchGeneration = 0;

  SearchCubit(this._searchMoviesUseCase) : super(SearchInitialState());

  Future<void> searchMovies(String query) async {
    final trimmedQuery = query.trim();
    final generation = ++_searchGeneration;

    if (trimmedQuery.isEmpty) {
      emit(SearchInitialState());
      return;
    }

    emit(SearchLoadingState());
    final result = await _searchMoviesUseCase(query: trimmedQuery);

    if (isClosed || generation != _searchGeneration) return;

    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        emit(SearchSuccessState(data ?? const []));
      case Failure<List<MovieEntity>>(:final message, :final exception):
        emit(
          SearchErrorState(
            message ?? exception.message ?? 'Failed to load movies',
          ),
        );
    }
  }
}
