import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/constants/movie_genres.dart';
import 'package:movie_app/core/di/di.dart';
import 'package:movie_app/core/shared_ui/movie_poster_card.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/ui/home/tabs/browse_tab/cubit/browse_cubit.dart';
import 'package:movie_app/ui/home/tabs/browse_tab/cubit/browse_state.dart';
import 'package:movie_app/ui/home/tabs/browse_tab/widgets/genre_chip_list.dart';

class BrowseTab extends StatelessWidget {
  final String? initialGenre;
  final ValueChanged<MovieEntity>? onMovieTap;

  const BrowseTab({
    super.key,
    this.initialGenre,
    this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    final startGenre = (initialGenre != null &&
            MovieGenres.all.contains(initialGenre))
        ? initialGenre!
        : MovieGenres.all.first;

    return BlocProvider(
      create: (_) => getIt<BrowseCubit>()..selectGenre(startGenre),
      child: _BrowseTabView(
        initialGenre: initialGenre,
        onMovieTap: onMovieTap,
      ),
    );
  }
}

class _BrowseTabView extends StatefulWidget {
  final String? initialGenre;
  final ValueChanged<MovieEntity>? onMovieTap;

  const _BrowseTabView({
    this.initialGenre,
    this.onMovieTap,
  });

  @override
  State<_BrowseTabView> createState() => _BrowseTabViewState();
}

class _BrowseTabViewState extends State<_BrowseTabView> {
  @override
  void didUpdateWidget(covariant _BrowseTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextGenre = widget.initialGenre;
    if (nextGenre != null &&
        nextGenre != oldWidget.initialGenre &&
        MovieGenres.all.contains(nextGenre)) {
      context.read<BrowseCubit>().selectGenre(nextGenre);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      bottom: false,
      child: BlocBuilder<BrowseCubit, BrowseState>(
        builder: (context, state) {
          return Column(
            children: [
              const SizedBox(height: 12),
              GenreChipList(
                genres: MovieGenres.all,
                selectedGenre: state.selectedGenre,
                onGenreSelected: (genre) {
                  context.read<BrowseCubit>().selectGenre(genre);
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _buildBody(context, state, colorScheme, l10n),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BrowseState state,
    ColorScheme colorScheme,
    AppLocalizations l10n,
  ) {
    if (state.isLoading && state.movies.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: colorScheme.primary),
      );
    }

    if (state.errorMessage != null && state.movies.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () =>
                    context.read<BrowseCubit>().refreshCurrentGenre(),
                child: Text(l10n.tryAgain),
              ),
            ],
          ),
        ),
      );
    }

    if (state.movies.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/empty_movies.png'),
            const SizedBox(height: 16),
            Text(
              l10n.noMoviesFound,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: colorScheme.primary,
      onRefresh: () => context.read<BrowseCubit>().refreshCurrentGenre(),
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.paddingOf(context).bottom + 96,
        ),
        itemCount: state.movies.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.67,
        ),
        itemBuilder: (context, index) {
          final movie = state.movies[index];
          return MoviePosterCard(
            movie: movie,
            borderRadius: 16,
            onTap: () => widget.onMovieTap?.call(movie),
          );
        },
      ),
    );
  }
}
