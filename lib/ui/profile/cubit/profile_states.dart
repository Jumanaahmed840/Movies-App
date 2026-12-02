import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/core/result/resources.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/models/user_model.dart';

class ProfileStates {
  final Resources<UserModel> profileResource;
  final Resources<void> signOutResource;
  final int selectedTabIndex;
  final List<MovieEntity> watchList;
  final List<MovieEntity> history;
  final int watchListCount;
  final int historyCount;

  const ProfileStates({
    this.profileResource = const Resources.initial(),
    this.signOutResource = const Resources.initial(),
    this.selectedTabIndex = 0,
    this.watchList = const [],
    this.history = const [],
    this.watchListCount = 0,
    this.historyCount = 0,
  });

  ProfileStates copyWith({
    Resources<UserModel>? profileResource,
    Resources<void>? signOutResource,
    int? selectedTabIndex,
    List<MovieEntity>? watchList,
    List<MovieEntity>? history,
    int? watchListCount,
    int? historyCount,
  }) {
    return ProfileStates(
      profileResource: profileResource ?? this.profileResource,
      signOutResource: signOutResource ?? this.signOutResource,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      watchList: watchList ?? this.watchList,
      history: history ?? this.history,
      watchListCount: watchListCount ?? this.watchListCount,
      historyCount: historyCount ?? this.historyCount,
    );
  }
}

sealed class ProfileAction {}

class LoadProfileAction extends ProfileAction {}

class SelectProfileTabAction extends ProfileAction {
  final int tabIndex;

  SelectProfileTabAction(this.tabIndex);
}

class EditProfileAction extends ProfileAction {}

class ProfileUpdatedAction extends ProfileAction {
  final UserModel user;

  ProfileUpdatedAction(this.user);
}

class SignOutAction extends ProfileAction {}

class OpenMovieDetailsAction extends ProfileAction {
  final MovieEntity movie;

  OpenMovieDetailsAction(this.movie);
}

sealed class ProfileNavigationAction {}

class NavigateToUpdateProfileScreen extends ProfileNavigationAction {
  final UserModel user;

  NavigateToUpdateProfileScreen(this.user);
}

class NavigateToMovieDetailsScreen extends ProfileNavigationAction {
  final int movieId;

  NavigateToMovieDetailsScreen(this.movieId);
}

class NavigateToLoginScreen extends ProfileNavigationAction {}

class ShowProfileErrorToast extends ProfileNavigationAction {
  final Errors error;

  ShowProfileErrorToast(this.error);
}
