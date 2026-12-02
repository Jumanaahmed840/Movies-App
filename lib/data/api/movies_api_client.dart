import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:movie_app/core/utils/provide_dio.dart';
import 'package:movie_app/data/models/movie_details_response.dart';
import 'package:movie_app/data/models/movies_list_response.dart';
import 'package:retrofit/retrofit.dart';

part 'movies_api_client.g.dart';

@singleton
@RestApi()
abstract class MoviesApiClient {
  @factoryMethod
  factory MoviesApiClient(Dio dio) = _MoviesApiClient;

  @GET(ApiConstants.listMovies)
  Future<MoviesListResponse> getMovies({
    @Query('limit') int limit = 20,
    @Query('page') int page = 1,
    @Query('sort_by') String? sortBy,
    @Query('order_by') String? orderBy,
    @Query('genre') String? genre,
    @Query('query_term') String? query,
  });

  @GET(ApiConstants.movieDetails)
  Future<MovieDetailsResponse> getMovieDetails({
    @Query('movie_id') required int movieId,
    @Query('with_images') bool withImages = true,
    @Query('with_cast') bool withCast = true,
  });

  @GET(ApiConstants.movieSuggestions)
  Future<MoviesListResponse> getMovieSuggestions({
    @Query('movie_id') required int movieId,
  });
}
