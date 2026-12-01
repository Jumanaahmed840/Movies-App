import 'package:flutter/material.dart';
import 'package:movie_app/core/shared_ui/rating_badge.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';

class MoviePosterCard extends StatelessWidget {
  final MovieEntity movie;
  final double? width;
  final double? height;
  final double borderRadius;
  final VoidCallback? onTap;

  const MoviePosterCard({
    super.key,
    required this.movie,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          width: width,
          height: height,
          color: colorScheme.surface,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _PosterImage(imageUrl: movie.posterImage),
              PositionedDirectional(
                top: 8,
                start: 8,
                child: RatingBadge(rating: movie.rating),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterImage extends StatelessWidget {
  final String imageUrl;

  const _PosterImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (imageUrl.isEmpty) {
      return _placeholder(colorScheme, Icons.movie_outlined);
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        final percent = loadingProgress.expectedTotalBytes != null
            ? loadingProgress.cumulativeBytesLoaded /
                loadingProgress.expectedTotalBytes!
            : null;
        return Container(
          color: colorScheme.surface,
          child: Center(
            child: CircularProgressIndicator(
              value: percent,
              strokeWidth: 2.5,
              color: colorScheme.primary,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) =>
          _placeholder(colorScheme, Icons.broken_image_outlined),
    );
  }

  Widget _placeholder(ColorScheme cs, IconData icon) => Container(
        color: cs.surface,
        child: Center(
          child: Icon(
            icon,
            color: cs.onSurface.withValues(alpha: 0.4),
            size: 40,
          ),
        ),
      );
}


