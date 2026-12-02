import 'package:flutter/material.dart';
import 'package:movie_app/domain/entities/movie_details_entity.dart';

class MovieDetailsHeader extends StatelessWidget {
  final MovieDetailsEntity movie;
  final VoidCallback onBackTap;
  final VoidCallback onBookmarkTap;
  final VoidCallback onPlayTap;

  const MovieDetailsHeader({
    super.key,
    required this.movie,
    required this.onBackTap,
    required this.onBookmarkTap,
    required this.onPlayTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final heroHeight = (MediaQuery.sizeOf(context).height * 0.62).clamp(440.0, 580.0);
    final imageUrl =
        movie.posterImage.isNotEmpty ? movie.posterImage : movie.backdropImage;

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl.isNotEmpty)
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: colorScheme.surface,
                child: Icon(
                  Icons.movie_outlined,
                  size: 64,
                  color: colorScheme.onSurface.withValues(alpha: 0.35),
                ),
              ),
            )
          else
            Container(color: colorScheme.surface),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.35, 0.78, 1.0],
                colors: [
                  Color(0x99121312),
                  Color(0x22121312),
                  Color(0xCC121312),
                  Color(0xFF121312),
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Align(
                alignment: Alignment.topCenter,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: onBackTap,
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: colorScheme.onSurface,
                        size: 26,
                      ),
                    ),
                    IconButton(
                      onPressed: onBookmarkTap,
                      icon: Icon(
                        movie.isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: movie.isBookmarked
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: GestureDetector(
              onTap: onPlayTap,
              child: Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.primary.withValues(alpha: 0.35),
                  border: Border.all(
                    color: colorScheme.primary,
                    width: 2.5,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primary,
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: colorScheme.onSurface,
                      size: 42,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  movie.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 8),
                if (movie.year > 0)
                  Text(
                    '${movie.year}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.75),
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
