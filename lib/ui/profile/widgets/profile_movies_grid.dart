import 'package:flutter/material.dart';
import 'package:movie_app/core/shared_ui/movie_poster_card.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';

class ProfileMoviesGrid extends StatelessWidget {
  final List<MovieEntity> movies;
  final ValueChanged<MovieEntity> onMovieTap;

  const ProfileMoviesGrid({
    super.key,
    required this.movies,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsetsDirectional.fromSTEB(12, 12, 12, MediaQuery.paddingOf(context).bottom + 96,),
      itemCount: movies.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.67,
      ),
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MoviePosterCard(
          movie: movie,
          borderRadius: 14,
          onTap: () => onMovieTap(movie),
        );
      },
    );
  }
}
