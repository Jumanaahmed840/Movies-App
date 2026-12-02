import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/di/di.dart';
import 'package:movie_app/core/utils/app_toaster.dart';
import 'package:movie_app/domain/entities/movie_details_entity.dart';
import 'package:movie_app/domain/usecases/add_to_history_usecase.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/ui/movie_details/cubit/movie_details_cubit.dart';
import 'package:movie_app/ui/movie_details/cubit/movie_details_state.dart';
import 'package:movie_app/ui/movie_details/widgets/movie_cast_section.dart';
import 'package:movie_app/ui/movie_details/widgets/movie_details_header.dart';
import 'package:movie_app/ui/movie_details/widgets/movie_genres_section.dart';
import 'package:movie_app/ui/movie_details/widgets/movie_screenshots_section.dart';
import 'package:movie_app/ui/movie_details/widgets/similar_movies_section.dart';
import 'package:url_launcher/url_launcher.dart';

class MovieDetailsTab extends StatelessWidget {
  static const String routeName = '/movie-details';

  final int? movieId;

  const MovieDetailsTab({super.key, this.movieId});

  @override
  Widget build(BuildContext context) {
    final routeArg = ModalRoute.of(context)?.settings.arguments;
    final resolvedMovieId = movieId ?? (routeArg is int ? routeArg : 0);

    return BlocProvider(
      create: (_) =>
          getIt<MovieDetailsCubit>()..loadMovieDetails(resolvedMovieId),
      child: _MovieDetailsView(movieId: resolvedMovieId),
    );
  }
}

class _MovieDetailsView extends StatelessWidget {
  final int movieId;

  const _MovieDetailsView({required this.movieId});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
        builder: (context, state) {
          if (state.isLoading && state.movieDetails == null) {
            return Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            );
          }

          if (state.errorMessage != null && state.movieDetails == null) {
            return _MovieDetailsErrorView(
              message: state.errorMessage ?? l10n.authUnknownError,
              retryLabel: l10n.tryAgain,
              onBack: () => Navigator.of(context).pop(),
              onRetry: () =>
                  context.read<MovieDetailsCubit>().loadMovieDetails(movieId),
            );
          }

          final movie = state.movieDetails;
          if (movie == null) {
            return const SizedBox.shrink();
          }

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MovieDetailsHeader(
                  movie: movie,
                  onBackTap: () => Navigator.of(context).pop(),
                  onBookmarkTap: () =>
                      context.read<MovieDetailsCubit>().toggleBookmark(),
                  onPlayTap: () =>
                      _openMovieLink(context, movie, preferTrailer: true),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.secondary,
                            foregroundColor: colorScheme.onSecondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () => _openMovieLink(
                            context,
                            movie,
                            preferTrailer: false,
                          ),
                          child: Text(
                            l10n.watch,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _MovieStatsRow(movie: movie),
                      if (movie.screenshots.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        MovieScreenshotsSection(screenshots: movie.screenshots),
                      ],
                      if (state.similarMovies.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        SimilarMoviesSection(
                          movies: state.similarMovies,
                          onMovieTap: (similarMovie) {
                            if (getIt.isRegistered<AddToHistoryUseCase>()) {
                              getIt<AddToHistoryUseCase>()(similarMovie);
                            }
                            Navigator.of(context).pushNamed(
                              MovieDetailsTab.routeName,
                              arguments: similarMovie.id,
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 24),
                      _MovieSummarySection(description: movie.description),
                      if (movie.cast.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        MovieCastSection(cast: movie.cast),
                      ],
                      if (movie.genres.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        MovieGenresSection(genres: movie.genres),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  Future<void> _openMovieLink(
    BuildContext context,
    MovieDetailsEntity movie, {
    required bool preferTrailer,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    context.read<MovieDetailsCubit>().recordHistory();

    final trailerUrl = movie.ytTrailerCode.isNotEmpty
        ? 'https://www.youtube.com/watch?v=${movie.ytTrailerCode}'
        : '';
    final target = preferTrailer
        ? (trailerUrl.isNotEmpty ? trailerUrl : movie.watchUrl)
        : (movie.watchUrl.isNotEmpty ? movie.watchUrl : trailerUrl);

    final uri = Uri.tryParse(target);
    if (target.isEmpty || uri == null) {
      AppToaster.showError(l10n.unableToOpenLink);
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        AppToaster.showError(l10n.unableToOpenLink);
      }
    } catch (_) {
      if (context.mounted) {
        AppToaster.showError(l10n.unableToOpenLink);
      }
    }
  }
}

class _MovieStatsRow extends StatelessWidget {
  final MovieDetailsEntity movie;

  const _MovieStatsRow({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatChip(icon: Icons.favorite, value: '${movie.likesCount}'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatChip(
            icon: Icons.access_time_filled,
            value: '${movie.runtime}',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatChip(
            icon: Icons.star,
            value: movie.rating.toStringAsFixed(1),
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;

  const _StatChip({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: colorScheme.primary, size: 24),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieSummarySection extends StatelessWidget {
  final String description;

  const _MovieSummarySection({required this.description});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.summary,
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          description.isNotEmpty ? description : l10n.noSummaryAvailable,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.9),
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _MovieDetailsErrorView extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onBack;
  final VoidCallback onRetry;

  const _MovieDetailsErrorView({
    required this.message,
    required this.retryLabel,
    required this.onBack,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconButton(
              onPressed: onBack,
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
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
                    ElevatedButton(onPressed: onRetry, child: Text(retryLabel)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
