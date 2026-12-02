import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/di/di.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/ui/home/tabs/home_tab/cubit/home_tab_cubit.dart';
import 'package:movie_app/ui/home/tabs/home_tab/cubit/home_tab_states.dart';
import 'package:movie_app/ui/home/tabs/home_tab/widgets/available_now_carousel.dart';
import 'package:movie_app/ui/home/tabs/home_tab/widgets/dynamic_movie_background.dart';
import 'package:movie_app/ui/home/tabs/home_tab/widgets/genre_movies_section.dart';

class HomeTab extends StatelessWidget {
  final ValueChanged<String>? onSeeMoreGenreTap;
  final ValueChanged<MovieEntity>? onMovieTap;

  const HomeTab({
    super.key,
    this.onSeeMoreGenreTap,
    this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeTabCubit>()..loadHomeMovies(),
      child: _HomeTabView(
        onSeeMoreGenreTap: onSeeMoreGenreTap,
        onMovieTap: onMovieTap,
      ),
    );
  }
}

class _HomeTabView extends StatelessWidget {
  final ValueChanged<String>? onSeeMoreGenreTap;
  final ValueChanged<MovieEntity>? onMovieTap;

  const _HomeTabView({
    this.onSeeMoreGenreTap,
    this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<HomeTabCubit, HomeTabState>(
      builder: (context, state) {
        if (state.isLoading && state.availableMovies.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: colorScheme.primary),
          );
        }

        if (state.errorMessage != null &&
            state.availableMovies.isEmpty &&
            state.genreSections.isEmpty) {
          return _HomeErrorView(
            message: state.errorMessage ?? l10n.authNetworkError,
            retryLabel: l10n.next,
            onRetry: () => context.read<HomeTabCubit>().loadHomeMovies(),
          );
        }

        return _HomeContentView(
          state: state,
          onSeeMoreGenreTap: onSeeMoreGenreTap,
          onMovieTap: onMovieTap,
        );
      },
    );
  }
}

class _HomeErrorView extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _HomeErrorView({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 56,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeContentView extends StatelessWidget {
  final HomeTabState state;
  final ValueChanged<String>? onSeeMoreGenreTap;
  final ValueChanged<MovieEntity>? onMovieTap;

  const _HomeContentView({
    required this.state,
    this.onSeeMoreGenreTap,
    this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final featuredMovie = state.currentFeaturedMovie;
    final backgroundUrl = (featuredMovie?.posterImage.isNotEmpty ?? false)
        ? featuredMovie!.posterImage
        : (featuredMovie?.backdropImage ?? '');

    return RefreshIndicator(
      color: colorScheme.primary,
      onRefresh: () => context.read<HomeTabCubit>().loadHomeMovies(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + 96,
        ),
        child: Stack(
          children: [
            DynamicMovieBackground(
              imageUrl: backgroundUrl,
              height: screenHeight * 0.68,
            ),
            SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),
                  Image.asset(
                    'assets/Available Now.png',
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  AvailableNowCarousel(
                    movies: state.availableMovies,
                    onPageChanged: (index) {
                      context.read<HomeTabCubit>().changeCarouselIndex(index);
                    },
                    onMovieTap: onMovieTap,
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Image.asset(
                      'assets/Watch Now.png',
                      height: 110,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (state.isLoading && state.genreSections.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: CircularProgressIndicator(
                        color: colorScheme.primary,
                      ),
                    )
                  else if (state.genreSections.isNotEmpty)
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: state.genreSections.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 24),
                      itemBuilder: (context, index) {
                        final section = state.genreSections[index];
                        return GenreMoviesSection(
                          title: section.genre,
                          movies: section.movies,
                          onSeeMoreTap: onSeeMoreGenreTap != null
                              ? () => onSeeMoreGenreTap!(section.genre)
                              : null,
                          onMovieTap: onMovieTap,
                        );
                      },
                    ),
                  if (state.isLoadingMoreGenres)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
