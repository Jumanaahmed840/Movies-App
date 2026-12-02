import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/di/di.dart';
import 'package:movie_app/core/shared_ui/button.dart';
import 'package:movie_app/core/utils/app_toaster.dart';
import 'package:movie_app/core/utils/auth_error_mapper.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/models/user_model.dart';
import 'package:movie_app/ui/auth/login/login_screen.dart';
import 'package:movie_app/ui/movie_details/movie_details_tab.dart';
import 'package:movie_app/ui/profile/cubit/profile_cubit.dart';
import 'package:movie_app/ui/profile/cubit/profile_states.dart';
import 'package:movie_app/ui/profile/update_profile/update_profile_screen.dart';
import 'package:movie_app/ui/profile/widgets/profile_empty_state.dart';
import 'package:movie_app/ui/profile/widgets/profile_header.dart';
import 'package:movie_app/ui/profile/widgets/profile_movies_grid.dart';

class ProfileScreen extends StatefulWidget {
  static const String routeName = 'profile_screen';

  final ProfileCubit? cubit;

  const ProfileScreen({super.key, this.cubit});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileCubit _cubit;
  late final bool _ownsCubit;
  StreamSubscription<ProfileNavigationAction>? _navSub;

  @override
  void initState() {
    super.initState();
    _ownsCubit = widget.cubit == null;
    _cubit = widget.cubit ??
        (getIt.isRegistered<ProfileCubit>()
            ? getIt<ProfileCubit>()
            : ProfileCubit());
    _navSub = _cubit.navigation.listen(_handleNavigation);
    _cubit.doAction(LoadProfileAction());
  }

  @override
  void dispose() {
    _navSub?.cancel();
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  void _handleNavigation(ProfileNavigationAction effect) {
    if (!mounted) return;
    switch (effect) {
      case NavigateToUpdateProfileScreen(:final user):
        Navigator.pushNamed(
          context,
          UpdateProfileScreen.routeName,
          arguments: user,
        ).then(_onUpdateProfileResult);
      case NavigateToMovieDetailsScreen(:final movieId):
        Navigator.pushNamed(
          context,
          MovieDetailsTab.routeName,
          arguments: movieId,
        );
      case NavigateToLoginScreen():
        Navigator.pushNamedAndRemoveUntil(
          context,
          LoginScreen.routeName,
          (_) => false,
        );
      case ShowProfileErrorToast(:final error):
        AppToaster.showError(localizeAuthError(context, error));
    }
  }

  void _onUpdateProfileResult(Object? result) {
    if (!mounted || result is! UserModel) return;
    _cubit.doAction(ProfileUpdatedAction(result));
  }

  void _onRetry() => _cubit.doAction(LoadProfileAction());

  void _onEditProfile() => _cubit.doAction(EditProfileAction());

  void _onExit() => _cubit.doAction(SignOutAction());

  void _onTabSelected(int index) {
    _cubit.doAction(SelectProfileTabAction(index));
  }

  void _onMovieTap(MovieEntity movie) {
    _cubit.doAction(OpenMovieDetailsAction(movie));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<ProfileCubit, ProfileStates>(
        builder: (context, state) {
          final user = state.profileResource.data;
          if (state.profileResource.isError && user == null) {
            return _ProfileErrorView(onRetry: _onRetry);
          }
          if (user == null) {
            return Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          }
          return _ProfileContent(
            user: user,
            state: state,
            onEditProfile: _onEditProfile,
            onExit: _onExit,
            onTabSelected: _onTabSelected,
            onMovieTap: _onMovieTap,
          );
        },
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final UserModel user;
  final ProfileStates state;
  final VoidCallback onEditProfile;
  final VoidCallback onExit;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<MovieEntity> onMovieTap;

  const _ProfileContent({
    required this.user,
    required this.state,
    required this.onEditProfile,
    required this.onExit,
    required this.onTabSelected,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isWatchListTab = state.selectedTabIndex == 0;
    final emptyLabel = isWatchListTab ? l10n.emptyWatchList : l10n.emptyHistory;
    final movies = isWatchListTab ? state.watchList : state.history;

    return Column(
      children: [
        ProfileHeader(
          user: user,
          watchListCount: state.watchListCount,
          historyCount: state.historyCount,
          selectedTabIndex: state.selectedTabIndex,
          isSigningOut: state.signOutResource.isLoading,
          onEditProfile: onEditProfile,
          onExit: onExit,
          onTabSelected: onTabSelected,
        ),
        Expanded(
          child: movies.isEmpty
              ? ProfileEmptyState(semanticLabel: emptyLabel)
              : ProfileMoviesGrid(movies: movies, onMovieTap: onMovieTap),
        ),
      ],
    );
  }
}

class _ProfileErrorView extends StatelessWidget {
  final VoidCallback onRetry;

  const _ProfileErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.authUnknownError,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge,
            ),
            SizedBox(height: 16),
            Button(text: l10n.retry, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
