import 'package:flutter/material.dart';
import 'package:movie_app/core/shared_ui/movie_poster_card.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/l10n/app_localizations.dart';

class SimilarMoviesSection extends StatelessWidget {
  final List<MovieEntity> movies;
  final ValueChanged<MovieEntity> onMovieTap;

  const SimilarMoviesSection({
    super.key,
    required this.movies,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayMovies = movies.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.similar,
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: displayMovies.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.67,
          ),
          itemBuilder: (context, index) {
            final movie = displayMovies[index];
            return MoviePosterCard(
              movie: movie,
              borderRadius: 16,
              onTap: () => onMovieTap(movie),
            );
          },
        ),
      ],
    );
  }
}
