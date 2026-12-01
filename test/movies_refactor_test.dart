import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/core/constants/movie_genres.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/data/api/movies_api_client.dart';
import 'package:movie_app/data/mappers/movies_mapper.dart';
import 'package:movie_app/data/models/movie_details_response.dart';
import 'package:movie_app/data/models/movies_list_response.dart';
import 'package:movie_app/data/repository/movies_repo_impl.dart';
import 'package:movie_app/domain/entities/movie_details_entity.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/repositories/movies_repo.dart';
import 'package:movie_app/domain/usecases/get_available_movies_usecase.dart';
import 'package:movie_app/domain/usecases/get_movies_by_genre_usecase.dart';
import 'package:movie_app/ui/home/tabs/home_tab/cubit/home_tab_cubit.dart';

class _FakeMoviesApiClient implements MoviesApiClient {
  MoviesListResponse? listResponse;
  MovieDetailsResponse? detailsResponse;
  Object? errorToThrow;

  @override
  Future<MoviesListResponse> getMovies({
    int limit = 20,
    int page = 1,
    String? sortBy,
    String? orderBy,
    String? genre,
    String? query,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return listResponse!;
  }

  @override
  Future<MovieDetailsResponse> getMovieDetails({
    required int movieId,
    bool withImages = true,
    bool withCast = true,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return detailsResponse!;
  }
}

class _FakeMoviesRepo implements MoviesRepo {
  final Map<String, ApiResult<List<MovieEntity>>> responsesByGenre;

  _FakeMoviesRepo(this.responsesByGenre);

  @override
  Future<ApiResult<List<MovieEntity>>> getMovies({
    int limit = 20,
    int page = 1,
    String? sortBy,
    String? orderBy,
    String? genre,
    String? query,
  }) async {
    return responsesByGenre[genre ?? 'available'] ?? const Success([]);
  }

  @override
  Future<ApiResult<MovieDetailsEntity>> getMovieDetails(int movieId) {
    throw UnimplementedError();
  }
}

void main() {
  group('MoviesMapper', () {
    final mapper = MoviesMapper();

    test('falls back backdrop to backgroundImage then posterImage', () {
      const dto1 = MovieDto(
        id: 1,
        title: 'A',
        largeCoverImage: 'poster.jpg',
        backgroundImage: 'bg.jpg',
        backgroundImageOriginal: '',
      );
      const dto2 = MovieDto(
        id: 2,
        title: 'B',
        largeCoverImage: 'poster2.jpg',
      );

      expect(mapper.toMovieEntity(dto1).backdropImage, 'bg.jpg');
      expect(mapper.toMovieEntity(dto2).backdropImage, 'poster2.jpg');
    });

    test('filters empty screenshots and prefers descriptionFull', () {
      const dto = MovieDetailsDto(
        id: 10,
        title: 'Test',
        largeCoverImage: 'poster.jpg',
        backgroundImageOriginal: 'orig.jpg',
        descriptionFull: 'Full desc',
        descriptionIntro: 'Intro desc',
        largeScreenshotImage1: 's1.jpg',
        largeScreenshotImage2: '',
        largeScreenshotImage3: 's3.jpg',
      );

      final entity = mapper.toMovieDetailsEntity(dto);
      expect(entity.backdropImage, 'orig.jpg');
      expect(entity.description, 'Full desc');
      expect(entity.screenshots, ['s1.jpg', 's3.jpg']);
    });
  });

  group('MoviesRepoImpl', () {
    test('returns Failure when API status is not ok', () async {
      final client = _FakeMoviesApiClient()
        ..listResponse = const MoviesListResponse(
          status: 'error',
          statusMessage: 'Query failed',
        );
      final repo = MoviesRepoImpl(client, MoviesMapper());

      final result = await repo.getMovies();
      expect(result, isA<Failure<List<MovieEntity>>>());
      expect((result as Failure).message, 'Query failed');
    });

    test('returns NetworkError on DioException connectionTimeout', () async {
      final client = _FakeMoviesApiClient()
        ..errorToThrow = DioException(
          requestOptions: RequestOptions(path: '/list_movies.json'),
          type: DioExceptionType.connectionTimeout,
          message: 'Timed out',
        );
      final repo = MoviesRepoImpl(client, MoviesMapper());

      final result = await repo.getMovies();
      expect(result, isA<Failure<List<MovieEntity>>>());
      expect((result as Failure).exception, isA<NetworkError>());
    });
  });

  group('HomeTabCubit', () {
    test('loads available and genre movies and preserves valid index', () async {
      final available = [
        const MovieEntity(
          id: 1,
          title: 'Movie 1',
          posterImage: 'p1',
          backdropImage: 'b1',
          rating: 8.1,
          genres: ['Drama'],
          dateAddedUnix: 2000,
        ),
        const MovieEntity(
          id: 2,
          title: 'Movie 2',
          posterImage: 'p2',
          backdropImage: 'b2',
          rating: 7.5,
          genres: ['Action'],
          dateAddedUnix: 1000,
        ),
      ];
      final repo = _FakeMoviesRepo({
        'available': Success(available),
        for (final genre in MovieGenres.all) genre: Success([available[1]]),
      });

      final cubit = HomeTabCubit(
        GetAvailableMoviesUseCase(repo),
        GetMoviesByGenreUseCase(repo),
      );

      await cubit.loadHomeMovies();
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.isLoadingMoreGenres, isFalse);
      expect(cubit.state.availableMovies, hasLength(2));
      expect(cubit.state.genreSections, hasLength(MovieGenres.all.length));
      expect(cubit.state.currentCarouselIndex, 0);

      final firstOrder = cubit.state.genreSections
          .map((section) => section.genre)
          .toList();

      cubit.changeCarouselIndex(1);
      expect(cubit.state.currentFeaturedMovie?.id, 2);

      await cubit.loadHomeMovies();
      expect(cubit.state.currentCarouselIndex, 1);

      final refreshedOrder = cubit.state.genreSections
          .map((section) => section.genre)
          .toList();
      expect(refreshedOrder, isNot(equals(firstOrder)));

      await cubit.close();
    });

    test('sorts available movies by newest dateAddedUnix first', () async {
      final older = const MovieEntity(
        id: 1,
        title: 'Older',
        posterImage: 'p1',
        backdropImage: 'b1',
        rating: 7.0,
        genres: ['Action'],
        dateAddedUnix: 1000,
      );
      final newer = const MovieEntity(
        id: 2,
        title: 'Newer',
        posterImage: 'p2',
        backdropImage: 'b2',
        rating: 6.5,
        genres: ['Drama'],
        dateAddedUnix: 2000,
      );

      final repo = _FakeMoviesRepo({
        'available': Success([older, newer]),
      });
      final useCase = GetAvailableMoviesUseCase(repo);

      final result = await useCase();
      final movies = (result as Success<List<MovieEntity>>).data!;
      expect(movies.map((m) => m.id).toList(), [2, 1]);
    });
  });
}
