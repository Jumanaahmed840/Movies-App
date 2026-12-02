// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:movie_app/core/utils/provide_dio.dart' as _i66;
import 'package:movie_app/data/api/movies_api_client.dart' as _i169;
import 'package:movie_app/data/mappers/movies_mapper.dart' as _i17;
import 'package:movie_app/data/repository/movies_repo_impl.dart' as _i785;
import 'package:movie_app/domain/repositories/movies_repo.dart' as _i53;
import 'package:movie_app/domain/usecases/get_available_movies_usecase.dart'
    as _i725;
import 'package:movie_app/domain/usecases/get_movie_details_usecase.dart'
    as _i695;
import 'package:movie_app/domain/usecases/get_movie_suggestions_usecase.dart'
    as _i612;
import 'package:movie_app/domain/usecases/get_movies_by_genre_usecase.dart'
    as _i927;
import 'package:movie_app/domain/usecases/search_movies_use_case.dart' as _i102;
import 'package:movie_app/ui/home/tabs/browse_tab/cubit/browse_cubit.dart'
    as _i102;
import 'package:movie_app/ui/home/tabs/home_tab/cubit/home_tab_cubit.dart'
    as _i30;
import 'package:movie_app/ui/home/tabs/search_tab/cubit/search_cubit.dart'
    as _i153;
import 'package:movie_app/ui/movie_details/cubit/movie_details_cubit.dart'
    as _i551;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final dioModule = _$DioModule();
    gh.factory<_i17.MoviesMapper>(() => _i17.MoviesMapper());
    gh.singleton<_i361.Dio>(() => dioModule.dio);
    gh.singleton<_i169.MoviesApiClient>(
      () => _i169.MoviesApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i53.MoviesRepo>(
      () => _i785.MoviesRepoImpl(
        gh<_i169.MoviesApiClient>(),
        gh<_i17.MoviesMapper>(),
      ),
    );
    gh.factory<_i725.GetAvailableMoviesUseCase>(
      () => _i725.GetAvailableMoviesUseCase(gh<_i53.MoviesRepo>()),
    );
    gh.factory<_i695.GetMovieDetailsUseCase>(
      () => _i695.GetMovieDetailsUseCase(gh<_i53.MoviesRepo>()),
    );
    gh.factory<_i612.GetMovieSuggestionsUseCase>(
      () => _i612.GetMovieSuggestionsUseCase(gh<_i53.MoviesRepo>()),
    );
    gh.factory<_i927.GetMoviesByGenreUseCase>(
      () => _i927.GetMoviesByGenreUseCase(gh<_i53.MoviesRepo>()),
    );
    gh.factory<_i102.SearchMoviesUseCase>(
      () => _i102.SearchMoviesUseCase(gh<_i53.MoviesRepo>()),
    );
    gh.factory<_i551.MovieDetailsCubit>(
      () => _i551.MovieDetailsCubit(
        gh<_i695.GetMovieDetailsUseCase>(),
        gh<_i612.GetMovieSuggestionsUseCase>(),
      ),
    );
    gh.factory<_i102.BrowseCubit>(
      () => _i102.BrowseCubit(gh<_i927.GetMoviesByGenreUseCase>()),
    );
    gh.factory<_i153.SearchCubit>(
      () => _i153.SearchCubit(gh<_i102.SearchMoviesUseCase>()),
    );
    gh.factory<_i30.HomeTabCubit>(
      () => _i30.HomeTabCubit(
        gh<_i725.GetAvailableMoviesUseCase>(),
        gh<_i927.GetMoviesByGenreUseCase>(),
      ),
    );
    return this;
  }
}

class _$DioModule extends _i66.DioModule {}
