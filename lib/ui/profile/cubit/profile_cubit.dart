import 'dart:async';

import 'package:movie_app/core/base/base_cubit.dart';
import 'package:movie_app/core/di/di.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/core/result/resources.dart';
import 'package:movie_app/data/repository/profile_repository.dart';
import 'package:movie_app/data/repository/profile_repository_impl.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/entities/movie_lists_entity.dart';
import 'package:movie_app/domain/usecases/add_to_history_usecase.dart';
import 'package:movie_app/domain/usecases/init_movie_lists_usecase.dart';
import 'package:movie_app/domain/usecases/watch_movie_lists_usecase.dart';
import 'package:movie_app/models/user_model.dart';
import 'package:movie_app/ui/profile/cubit/profile_states.dart';

class ProfileCubit
    extends BaseCubit<ProfileStates, ProfileAction, ProfileNavigationAction> {
  final ProfileRepository _profileRepository;
  final InitMovieListsUseCase? _initMovieListsUseCase;
  final WatchMovieListsUseCase? _watchMovieListsUseCase;
  final AddToHistoryUseCase? _addToHistoryUseCase;
  StreamSubscription<MovieListsEntity>? _listsSub;

  ProfileCubit({
    ProfileRepository? profileRepository,
    InitMovieListsUseCase? initMovieListsUseCase,
    WatchMovieListsUseCase? watchMovieListsUseCase,
    AddToHistoryUseCase? addToHistoryUseCase,
  }) : _profileRepository = profileRepository ?? ProfileRepositoryImpl(),
       _initMovieListsUseCase =
           initMovieListsUseCase ?? _resolveIfRegistered<InitMovieListsUseCase>(),
       _watchMovieListsUseCase =
           watchMovieListsUseCase ??
           _resolveIfRegistered<WatchMovieListsUseCase>(),
       _addToHistoryUseCase =
           addToHistoryUseCase ?? _resolveIfRegistered<AddToHistoryUseCase>(),
       super(
         _initialState(
           watchMovieListsUseCase ??
               _resolveIfRegistered<WatchMovieListsUseCase>(),
         ),
       ) {
    final watchUseCase = _watchMovieListsUseCase;
    if (watchUseCase != null) {
      _listsSub = watchUseCase().listen(_onMovieListsUpdated);
    }
    final initUseCase = _initMovieListsUseCase;
    if (initUseCase != null) {
      unawaited(initUseCase());
    }
  }

  static T? _resolveIfRegistered<T extends Object>() {
    return getIt.isRegistered<T>() ? getIt<T>() : null;
  }

  static ProfileStates _initialState(WatchMovieListsUseCase? watchUseCase) {
    final current = watchUseCase?.currentLists ?? const MovieListsEntity();
    return ProfileStates(
      watchList: current.watchList,
      history: current.history,
      watchListCount: current.watchList.length,
      historyCount: current.history.length,
    );
  }

  void _onMovieListsUpdated(MovieListsEntity lists) {
    if (isClosed) return;
    emit(
      state.copyWith(
        watchList: lists.watchList,
        history: lists.history,
        watchListCount: lists.watchList.length,
        historyCount: lists.history.length,
      ),
    );
  }

  @override
  Future<void> doAction(ProfileAction action) async {
    switch (action) {
      case LoadProfileAction():
        await _loadProfile();
      case SelectProfileTabAction(:final tabIndex):
        emit(state.copyWith(selectedTabIndex: tabIndex));
      case EditProfileAction():
        _openEditProfile();
      case ProfileUpdatedAction(:final user):
        emit(state.copyWith(profileResource: Resources.success(data: user)));
      case SignOutAction():
        await _signOut();
      case OpenMovieDetailsAction(:final movie):
        await _openMovieDetails(movie);
    }
  }

  Future<void> _loadProfile() async {
    emit(
      state.copyWith(
        profileResource: Resources.loading(data: state.profileResource.data),
      ),
    );
    final result = await _profileRepository.getProfile();
    if (isClosed) return;
    switch (result) {
      case Success<UserModel>():
        emit(
          state.copyWith(profileResource: Resources.success(data: result.data)),
        );
      case Failure<UserModel>():
        emit(
          state.copyWith(
            profileResource: Resources.failure(
              exception: result.exception,
              message: result.message,
              data: state.profileResource.data,
            ),
          ),
        );
        emitNavigation(ShowProfileErrorToast(result.exception));
    }
  }

  void _openEditProfile() {
    final user = state.profileResource.data;
    if (user == null) return;
    emitNavigation(NavigateToUpdateProfileScreen(user));
  }

  Future<void> _openMovieDetails(MovieEntity movie) async {
    final addToHistory = _addToHistoryUseCase;
    if (addToHistory != null) {
      await addToHistory(movie);
    }
    if (isClosed) return;
    emitNavigation(NavigateToMovieDetailsScreen(movie.id));
  }

  Future<void> _signOut() async {
    if (state.signOutResource.isLoading) return;
    emit(state.copyWith(signOutResource: const Resources.loading()));
    final result = await _profileRepository.signOut();
    if (isClosed) return;
    switch (result) {
      case Success<void>():
        emit(state.copyWith(signOutResource: const Resources.success()));
        emitNavigation(NavigateToLoginScreen());
      case Failure<void>():
        emit(
          state.copyWith(
            signOutResource: Resources.failure(
              exception: result.exception,
              message: result.message,
            ),
          ),
        );
        emitNavigation(ShowProfileErrorToast(result.exception));
    }
  }

  @override
  Future<void> close() {
    unawaited(_listsSub?.cancel());
    return super.close();
  }
}
