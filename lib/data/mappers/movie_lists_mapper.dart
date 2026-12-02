import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';

@injectable
class MovieListsMapper {
  String encodeMovies(List<MovieEntity> movies) {
    final serialized = movies.map(_toJson).toList();
    return jsonEncode(serialized);
  }

  List<MovieEntity> decodeMovies(String? rawJson) {
    if (rawJson == null || rawJson.isEmpty) return const [];
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return const [];
      return List.unmodifiable(decoded.whereType<Map>().map((entry) => _fromJson(Map<String, dynamic>.from(entry))),);
    } catch (_) {
      return const [];
    }
  }

  Map<String, dynamic> _toJson(MovieEntity movie) {
    return {
      'id': movie.id,
      'title': movie.title,
      'posterImage': movie.posterImage,
      'backdropImage': movie.backdropImage,
      'rating': movie.rating,
      'genres': movie.genres,
      'dateAdded': movie.dateAdded,
      'dateAddedUnix': movie.dateAddedUnix,
    };
  }

  MovieEntity _fromJson(Map<String, dynamic> json) {
    final genresRaw = json['genres'];
    final genres = genresRaw is List ? genresRaw.map((e) => e.toString()).toList() : const <String>[];
    return MovieEntity(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      posterImage: json['posterImage'] as String? ?? '',
      backdropImage: json['backdropImage'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      genres: genres,
      dateAdded: json['dateAdded'] as String? ?? '',
      dateAddedUnix: (json['dateAddedUnix'] as num?)?.toInt() ?? 0,
    );
  }
}
