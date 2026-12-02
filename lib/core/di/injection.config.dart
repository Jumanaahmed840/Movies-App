
import 'package:dio/dio.dart' ;
import 'package:get_it/get_it.dart' ;
import 'package:injectable/injectable.dart' ;

import '../../data/api/movies_api_client.dart' ;
import '../../data/mappers/movies_mapper.dart';
import '../../data/repository/movies_repo_impl.dart' ;
import '../../domain/repositories/movies_repo.dart' ;
import '../../domain/usecases/get_available_movies_usecase.dart' ;
import '../../domain/usecases/get_movie_details_usecase.dart' ;
import '../../domain/usecases/get_movie_suggestions_usecase.dart';
import '../../domain/usecases/get_movies_by_genre_usecase.dart' ;
import '../../domain/usecases/search_movies_use_case.dart';
import '../../ui/home/tabs/browse_tab/cubit/browse_cubit.dart';
import '../../ui/home/tabs/home_tab/cubit/home_tab_cubit.dart' ;
import '../../ui/home/tabs/search_tab/cubit/search_cubit.dart';
import '../../ui/movie_details/cubit/movie_details_cubit.dart';
import '../utils/provide_dio.dart' as dio_module;

extension GetItInjectableX on GetIt {
  GetIt init({
    String? environment,
    EnvironmentFilter? environmentFilter,
  }) {
    final gh = GetItHelper(this, environment, environmentFilter);
    final dioModule = _$DioModule();
    gh.factory<MoviesMapper>(() => MoviesMapper());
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
      ),
    );
    return this;
  }
}

class _$DioModule extends dio_module.DioModule {}
