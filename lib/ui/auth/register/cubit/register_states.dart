import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/core/result/resources.dart';
import 'package:movie_app/models/user_model.dart';

class RegisterStates {
  final Resources<UserModel> registerResource;
  final int selectedAvatarIndex;

  const RegisterStates({
    this.registerResource = const Resources.initial(),
    this.selectedAvatarIndex = 1,
  });

  RegisterStates copyWith({
    Resources<UserModel>? registerResource,
    int? selectedAvatarIndex,
  }) {
    return RegisterStates(
      registerResource: registerResource ?? this.registerResource,
      selectedAvatarIndex: selectedAvatarIndex ?? this.selectedAvatarIndex,
    );
  }
}

sealed class RegisterAction {}

class SelectAvatarAction extends RegisterAction {
  final int avatarIndex;
  SelectAvatarAction(this.avatarIndex);
}

class RegisterUserAction extends RegisterAction {
  final String name;
  final String email;
  final String password;
  final String phone;

  RegisterUserAction({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
  });
}

class NavigateToLoginAction extends RegisterAction {}

sealed class RegisterNavigationAction {}

class NavigateToLoginScreen extends RegisterNavigationAction {}

class ShowRegisterSuccessToast extends RegisterNavigationAction {
  final String userName;
  ShowRegisterSuccessToast(this.userName);
}

class ShowRegisterErrorToast extends RegisterNavigationAction {
  final Errors error;
  ShowRegisterErrorToast(this.error);
}
