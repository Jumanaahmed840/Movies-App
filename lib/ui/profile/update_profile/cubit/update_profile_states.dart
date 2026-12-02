import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/core/result/resources.dart';
import 'package:movie_app/models/user_model.dart';

class UpdateProfileStates {
  final int selectedAvatarIndex;
  final Resources<UserModel> updateResource;
  final Resources<void> deleteResource;
  final Resources<void> resetPasswordResource;

  const UpdateProfileStates({
    this.selectedAvatarIndex = 1,
    this.updateResource = const Resources.initial(),
    this.deleteResource = const Resources.initial(),
    this.resetPasswordResource = const Resources.initial(),
  });

  bool get isAnyLoading =>
      updateResource.isLoading ||
      deleteResource.isLoading ||
      resetPasswordResource.isLoading;

  UpdateProfileStates copyWith({
    int? selectedAvatarIndex,
    Resources<UserModel>? updateResource,
    Resources<void>? deleteResource,
    Resources<void>? resetPasswordResource,
  }) {
    return UpdateProfileStates(
      selectedAvatarIndex: selectedAvatarIndex ?? this.selectedAvatarIndex,
      updateResource: updateResource ?? this.updateResource,
      deleteResource: deleteResource ?? this.deleteResource,
      resetPasswordResource:
          resetPasswordResource ?? this.resetPasswordResource,
    );
  }
}

sealed class UpdateProfileAction {}

class SelectProfileAvatarAction extends UpdateProfileAction {
  final int avatarIndex;

  SelectProfileAvatarAction(this.avatarIndex);
}

class UpdateProfileDataAction extends UpdateProfileAction {
  final String name;
  final String phone;

  UpdateProfileDataAction({required this.name, required this.phone});
}

class SendResetPasswordAction extends UpdateProfileAction {}

class DeleteAccountAction extends UpdateProfileAction {}

sealed class UpdateProfileNavigationAction {}

class PopWithUpdatedUser extends UpdateProfileNavigationAction {
  final UserModel user;

  PopWithUpdatedUser(this.user);
}

class NavigateToLoginAfterDelete extends UpdateProfileNavigationAction {}

class ShowProfileUpdatedToast extends UpdateProfileNavigationAction {}

class ShowResetPasswordSentToast extends UpdateProfileNavigationAction {}

class ShowAccountDeletedToast extends UpdateProfileNavigationAction {}

class ShowUpdateProfileErrorToast extends UpdateProfileNavigationAction {
  final Errors error;

  ShowUpdateProfileErrorToast(this.error);
}
