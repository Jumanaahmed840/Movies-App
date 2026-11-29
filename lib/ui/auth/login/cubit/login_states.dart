import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/core/result/resources.dart';
import 'package:movie_app/models/user_model.dart';

class LoginStates {
  final Resources<UserModel> loginResource;
  final Resources<UserModel?> googleLoginResource;

  const LoginStates({
    this.loginResource = const Resources.initial(),
    this.googleLoginResource = const Resources.initial(),
  });

  bool get isAnyLoading => loginResource.isLoading || googleLoginResource.isLoading;

  LoginStates copyWith({
    Resources<UserModel>? loginResource,
    Resources<UserModel?>? googleLoginResource,
  }) {
    return LoginStates(
      loginResource: loginResource ?? this.loginResource,
      googleLoginResource: googleLoginResource ?? this.googleLoginResource,
    );
  }
}

sealed class LoginAction {}

class LoginWithEmailAction extends LoginAction {
  final String email;
  final String password;

  LoginWithEmailAction({required this.email, required this.password});
}

class LoginWithGoogleAction extends LoginAction {}
class NavigateToRegisterAction extends LoginAction {}
class NavigateToForgetPasswordAction extends LoginAction {}
sealed class LoginNavigationAction {}
class NavigateToHomeScreen extends LoginNavigationAction {}
class NavigateToRegisterScreen extends LoginNavigationAction {}
class NavigateToForgetPasswordScreen extends LoginNavigationAction {}

class ShowLoginErrorToast extends LoginNavigationAction {
  final Errors error;
  ShowLoginErrorToast(this.error);
}
