import 'package:flutter/material.dart';
import 'package:movie_app/core/shared_ui/movie_poster_card.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';

class AvailableNowCarousel extends StatefulWidget {
  final List<MovieEntity> movies;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<MovieEntity>? onMovieTap;

  const AvailableNowCarousel({
    super.key,
    required this.movies,
    required this.onPageChanged,
    this.onMovieTap,
  });

  @override
  State<AvailableNowCarousel> createState() => _AvailableNowCarouselState();
}

class _AvailableNowCarouselState extends State<AvailableNowCarousel> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.56);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.movies.isEmpty) {
      return const SizedBox(height: 320);
    }

    return SizedBox(
      height: 330,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.movies.length,
        onPageChanged: widget.onPageChanged,
        itemBuilder: (context, index) {
          final movie = widget.movies[index];
          return AnimatedBuilder(
            animation: _pageController,
            builder: (context, child) {
              final currentPage = _pageController.hasClients &&
                      _pageController.position.haveDimensions
                  ? (_pageController.page ?? 0.0)
                  : _pageController.initialPage.toDouble();
              final distance = (currentPage - index).abs().clamp(0.0, 1.0);
              final scale = 1.0 - (distance * 0.16);

              return Center(
                child: Transform.scale(
                  scale: scale,
                  child: child,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: MoviePosterCard(
                movie: movie,
                height: 320,
                borderRadius: 20,
                onTap: () => widget.onMovieTap?.call(movie),
              ),
            ),
          );
        },
      ),
    );
  }
}
