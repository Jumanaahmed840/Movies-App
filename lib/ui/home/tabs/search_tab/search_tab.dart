import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/di/di.dart';
import 'package:movie_app/core/shared_ui/custom_text_field.dart';
import 'package:movie_app/core/shared_ui/movie_poster_card.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/ui/home/tabs/search_tab/cubit/search_cubit.dart';
import 'package:movie_app/ui/home/tabs/search_tab/cubit/search_state.dart';

class SearchTab extends StatefulWidget {
  final ValueChanged<MovieEntity>? onMovieTap;

  const SearchTab({
    super.key,
    this.onMovieTap,
  });

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(BuildContext context, String text) {
    _debounce?.cancel();
    if (text.trim().isEmpty) {
      context.read<SearchCubit>().searchMovies(text);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<SearchCubit>().searchMovies(text);
    });
  }

  void _onQuerySubmitted(BuildContext context, String text) {
    _debounce?.cancel();
    context.read<SearchCubit>().searchMovies(text);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (_) => getIt<SearchCubit>(),
      child: Builder(
        builder: (context) {
          return SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _controller,
                    builder: (context, value, _) {
                      return CustomTextField(
                        controller: _controller,
                        hintText: l10n.search,
                        textInputAction: TextInputAction.search,
                        prefixIcon: const Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: 16,
                            end: 8,
                          ),
                          child: Icon(Icons.search, size: 26),
                        ),
                        suffixIcon: value.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _controller.clear();
                                  _debounce?.cancel();
                                  context.read<SearchCubit>().searchMovies('');
                                },
                                icon: const Icon(Icons.close),
                              )
                            : null,
                        onChanged: (text) => _onQueryChanged(context, text),
                        onFieldSubmitted: (text) =>
                            _onQuerySubmitted(context, text),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: BlocBuilder<SearchCubit, SearchState>(
                      builder: (context, state) {
                        if (state is SearchInitialState) {
                          return Center(
                            child: Image.asset('assets/empty_movies.png'),
                          );
                        } else if (state is SearchLoadingState) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: colorScheme.primary,
                            ),
                          );
                        } else if (state is SearchErrorState) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    state.errorMessage,
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyLarge,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () => context
                                        .read<SearchCubit>()
                                        .searchMovies(_controller.text),
                                    child: Text(l10n.tryAgain),
                                  ),
                                ],
                              ),
                            ),
                          );
                        } else if (state is SearchSuccessState) {
                          final movies = state.moviesList;
                          if (movies.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset('assets/empty_movies.png'),
                                  const SizedBox(height: 16),
                                  Text(
                                    l10n.noMoviesFound,
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            );
                          }
                          return GridView.builder(
                            padding: EdgeInsets.only(
                              bottom: MediaQuery.paddingOf(context).bottom + 96,
                            ),
                            itemCount: movies.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.67,
                            ),
                            itemBuilder: (context, index) {
                              final movie = movies[index];
                              return MoviePosterCard(
                                movie: movie,
                                borderRadius: 16,
                                onTap: () => widget.onMovieTap?.call(movie),
                              );
                            },
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
