import 'package:movie_app/core/base/base_cubit.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/core/result/resources.dart';
import 'package:movie_app/data/repository/profile_repository.dart';
import 'package:movie_app/data/repository/profile_repository_impl.dart';
import 'package:movie_app/models/user_model.dart';
import 'package:movie_app/ui/profile/update_profile/cubit/update_profile_states.dart';

class UpdateProfileCubit
    extends
        BaseCubit<
          UpdateProfileStates,
          UpdateProfileAction,
          UpdateProfileNavigationAction
        > {
  final ProfileRepository _profileRepository;

  UpdateProfileCubit({
    required int initialAvatarIndex,
    ProfileRepository? profileRepository,
  }) : _profileRepository = profileRepository ?? ProfileRepositoryImpl(),
       super(UpdateProfileStates(selectedAvatarIndex: initialAvatarIndex));

  @override
  Future<void> doAction(UpdateProfileAction action) async {
    switch (action) {
      case SelectProfileAvatarAction(:final avatarIndex):
        emit(state.copyWith(selectedAvatarIndex: avatarIndex));
      case UpdateProfileDataAction():
        await _updateProfile(action);
      case SendResetPasswordAction():
        await _sendResetPassword();
      case DeleteAccountAction():
        await _deleteAccount();
    }
  }

  Future<void> _updateProfile(UpdateProfileDataAction action) async {
    if (state.isAnyLoading) return;
    emit(state.copyWith(updateResource: const Resources.loading()));
    final result = await _profileRepository.updateProfile(
      name: action.name,
      phone: action.phone,
      avatarIndex: state.selectedAvatarIndex,
    );
    switch (result) {
      case Success<UserModel>():
        final updated = result.data;
        emit(state.copyWith(updateResource: Resources.success(data: updated)));
        emitNavigation(ShowProfileUpdatedToast());
        if (updated != null) {
          emitNavigation(PopWithUpdatedUser(updated));
        }
      case Failure<UserModel>():
        emit(
          state.copyWith(
            updateResource: Resources.failure(
              exception: result.exception,
              message: result.message,
            ),
          ),
        );
        emitNavigation(ShowUpdateProfileErrorToast(result.exception));
    }
  }

  Future<void> _sendResetPassword() async {
    if (state.isAnyLoading) return;
    emit(state.copyWith(resetPasswordResource: const Resources.loading()));
    final result = await _profileRepository.sendPasswordResetEmail();
    switch (result) {
      case Success<void>():
        emit(state.copyWith(resetPasswordResource: const Resources.success()));
        emitNavigation(ShowResetPasswordSentToast());
      case Failure<void>():
        emit(
          state.copyWith(
            resetPasswordResource: Resources.failure(
              exception: result.exception,
              message: result.message,
            ),
          ),
        );
        emitNavigation(ShowUpdateProfileErrorToast(result.exception));
    }
  }

  Future<void> _deleteAccount() async {
    if (state.isAnyLoading) return;
    emit(state.copyWith(deleteResource: const Resources.loading()));
    final result = await _profileRepository.deleteAccount();
    switch (result) {
      case Success<void>():
        emit(state.copyWith(deleteResource: const Resources.success()));
        emitNavigation(ShowAccountDeletedToast());
        emitNavigation(NavigateToLoginAfterDelete());
      case Failure<void>():
        emit(
          state.copyWith(
            deleteResource: Resources.failure(
              exception: result.exception,
              message: result.message,
            ),
          ),
        );
        emitNavigation(ShowUpdateProfileErrorToast(result.exception));
    }
  }
}
