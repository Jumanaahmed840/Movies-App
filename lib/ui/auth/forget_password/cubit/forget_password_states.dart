import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/core/result/resources.dart';

class ForgetPasswordStates {
  final Resources<void> resetResource;

  const ForgetPasswordStates({this.resetResource = const Resources.initial()});

  ForgetPasswordStates copyWith({Resources<void>? resetResource}) {
    return ForgetPasswordStates(
      resetResource: resetResource ?? this.resetResource,
    );
  }
}

sealed class ForgetPasswordAction {}

class SendPasswordResetAction extends ForgetPasswordAction {
  final String email;

  SendPasswordResetAction(this.email);
}

sealed class ForgetPasswordNavigationAction {}
class ShowResetSuccessToast extends ForgetPasswordNavigationAction {}
class ShowResetErrorToast extends ForgetPasswordNavigationAction {
  final Errors error;
  ShowResetErrorToast(this.error);
}
