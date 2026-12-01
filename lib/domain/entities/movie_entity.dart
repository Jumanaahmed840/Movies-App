class MovieEntity {
  final int id;
  final String title;
  final String posterImage;
  final String backdropImage;
  final double rating;
  final List<String> genres;
  final String dateAdded;
  final int dateAddedUnix;

  const MovieEntity({
    required this.id,
    required this.title,
    required this.posterImage,
    required this.backdropImage,
    required this.rating,
    required this.genres,
    this.dateAdded = '',
    this.dateAddedUnix = 0,
  });
}
