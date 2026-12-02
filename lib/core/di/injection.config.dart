import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import '../../data/api/movies_api_client.dart';
import '../../data/local/movie_lists_local_data_source.dart';
import '../../data/mappers/movie_lists_mapper.dart';
import '../../data/mappers/movies_mapper.dart';
import '../../data/repository/movie_lists_repo_impl.dart';
import '../../data/repository/movies_repo_impl.dart';
import '../../domain/repositories/movie_lists_repo.dart';
import '../../domain/repositories/movies_repo.dart';
import '../../domain/usecases/add_to_history_usecase.dart';
import '../../domain/usecases/get_available_movies_usecase.dart';
import '../../domain/usecases/get_movie_details_usecase.dart';
import '../../domain/usecases/get_movie_suggestions_usecase.dart';
import '../../domain/usecases/get_movies_by_genre_usecase.dart';
import '../../domain/usecases/init_movie_lists_usecase.dart';
import '../../domain/usecases/is_in_watch_list_usecase.dart';
import '../../domain/usecases/search_movies_use_case.dart';
import '../../domain/usecases/toggle_watch_list_usecase.dart';
import '../../domain/usecases/watch_movie_lists_usecase.dart';
import '../../ui/home/tabs/browse_tab/cubit/browse_cubit.dart';
import '../../ui/home/tabs/home_tab/cubit/home_tab_cubit.dart';
import '../../ui/home/tabs/search_tab/cubit/search_cubit.dart';
import '../../ui/movie_details/cubit/movie_details_cubit.dart';
import '../../ui/profile/cubit/profile_cubit.dart';
import '../utils/provide_dio.dart' as dio_module;

extension GetItInjectableX on GetIt {
  GetIt init({
    String? environment,
    EnvironmentFilter? environmentFilter,
  }) {
    final gh = GetItHelper(this, environment, environmentFilter);
    final dioModule = _$DioModule();
    gh.factory<MoviesMapper>(() => MoviesMapper());
    gh.factory<MovieListsMapper>(() => MovieListsMapper());
    gh.singleton<Dio>(() => dioModule.dio);
    gh.singleton<MoviesApiClient>(
      () => MoviesApiClient(gh<Dio>()),
    );
    gh.factory<MoviesRepo>(
      () => MoviesRepoImpl(
        gh<MoviesApiClient>(),
        gh<MoviesMapper>(),
      ),
    );
    //singleton created at startup
    //lazy singleton created on demand
    gh.lazySingleton<MovieListsLocalDataSource>(
      () => MovieListsLocalDataSource(gh<MovieListsMapper>()),
    );
    gh.lazySingleton<MovieListsRepo>(
      () => MovieListsRepoImpl(gh<MovieListsLocalDataSource>()),
    );
    gh.factory<GetAvailableMoviesUseCase>(
      () => GetAvailableMoviesUseCase(gh<MoviesRepo>()),
    );
    gh.factory<GetMovieDetailsUseCase>(
      () => GetMovieDetailsUseCase(gh<MoviesRepo>()),
    );
    gh.factory<GetMovieSuggestionsUseCase>(
      () => GetMovieSuggestionsUseCase(gh<MoviesRepo>()),
    );
    gh.factory<GetMoviesByGenreUseCase>(
      () => GetMoviesByGenreUseCase(gh<MoviesRepo>()),
    );
    gh.factory<SearchMoviesUseCase>(
      () => SearchMoviesUseCase(gh<MoviesRepo>()),
    );
    gh.factory<InitMovieListsUseCase>(
      () => InitMovieListsUseCase(gh<MovieListsRepo>()),
    );
    gh.factory<WatchMovieListsUseCase>(
      () => WatchMovieListsUseCase(gh<MovieListsRepo>()),
    );
    gh.factory<ToggleWatchListUseCase>(
      () => ToggleWatchListUseCase(gh<MovieListsRepo>()),
    );
    gh.factory<IsInWatchListUseCase>(
      () => IsInWatchListUseCase(gh<MovieListsRepo>()),
    );
    gh.factory<AddToHistoryUseCase>(
      () => AddToHistoryUseCase(gh<MovieListsRepo>()),
    );

    gh.factory<HomeTabCubit>(
      () => HomeTabCubit(
        gh<GetAvailableMoviesUseCase>(),
        gh<GetMoviesByGenreUseCase>(),
      ),
    );
    gh.factory<SearchCubit>(
      () => SearchCubit(gh<SearchMoviesUseCase>()),
    );
    gh.factory<BrowseCubit>(
      () => BrowseCubit(gh<GetMoviesByGenreUseCase>()),
    );
    gh.factory<MovieDetailsCubit>(
      () => MovieDetailsCubit(
        gh<GetMovieDetailsUseCase>(),
        gh<GetMovieSuggestionsUseCase>(),
        gh<IsInWatchListUseCase>(),
        gh<ToggleWatchListUseCase>(),
        gh<AddToHistoryUseCase>(),
      ),
    );
    gh.factory<ProfileCubit>(
      () => ProfileCubit(
        initMovieListsUseCase: gh<InitMovieListsUseCase>(),
        watchMovieListsUseCase: gh<WatchMovieListsUseCase>(),
        addToHistoryUseCase: gh<AddToHistoryUseCase>(),
      ),
    );
    return this;
  }
}

class _$DioModule extends dio_module.DioModule {}
