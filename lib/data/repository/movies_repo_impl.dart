import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/data/api/movies_api_client.dart';
import 'package:movie_app/data/mappers/movies_mapper.dart';
import 'package:movie_app/domain/entities/movie_details_entity.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/repositories/movies_repo.dart';

@Injectable(as: MoviesRepo)
class MoviesRepoImpl implements MoviesRepo {
  final MoviesApiClient _apiClient;
  final MoviesMapper _mapper;

  MoviesRepoImpl(this._apiClient, this._mapper);

  @override
  Future<ApiResult<List<MovieEntity>>> getMovies({
    int limit = 20,
    int page = 1,
    String? sortBy,
    String? orderBy,
    String? genre,
    String? query,
  }) {
    return _safeCall(() async {
      final response = await _apiClient.getMovies(
        limit: limit,
        page: page,
        sortBy: sortBy,
        orderBy: orderBy,
        genre: genre,
        query: query,
      );
      if (response.status != null && response.status != 'ok') {
        final message = response.statusMessage ?? 'Failed to load movies';
        return Failure(
          exception: UnknownError(message: message),
          message: message,
        );
      }
      final dtos = response.data?.movies ?? const [];
      return Success(_mapper.toMovieEntities(dtos));
    });
  }

  @override
  Future<ApiResult<MovieDetailsEntity>> getMovieDetails(int movieId) {
    return _safeCall(() async {
      final response = await _apiClient.getMovieDetails(movieId: movieId);
      final dto = response.data?.movie;
      if (dto == null || (response.status != null && response.status != 'ok')) {
        final message = response.statusMessage ?? 'Movie details not found';
        return Failure(
          exception: UnknownError(message: message),
          message: message,
        );
      }
      return Success(_mapper.toMovieDetailsEntity(dto));
    });
  }

  @override
  Future<ApiResult<List<MovieEntity>>> getMovieSuggestions(int movieId) {
    return _safeCall(() async {
      final response = await _apiClient.getMovieSuggestions(movieId: movieId);
      if (response.status != null && response.status != 'ok') {
        final message =
            response.statusMessage ?? 'Failed to load movie suggestions';
        return Failure(
          exception: UnknownError(message: message),
          message: message,
        );
      }
      final dtos = response.data?.movies ?? const [];
      return Success(_mapper.toMovieEntities(dtos));
    });
  }

  Future<ApiResult<T>> _safeCall<T>(Future<ApiResult<T>> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      final isNetwork = e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout;

      if (isNetwork) {
        return Failure(
          exception: NetworkError(message: e.message),
          message: e.message,
        );
      }
      return Failure(
        exception: UnknownError(message: e.message, cause: e),
        message: e.message,
      );
    } catch (e) {
      return Failure(
        exception: UnknownError(message: e.toString(), cause: e),
        message: e.toString(),
      );
    }
  }
}
