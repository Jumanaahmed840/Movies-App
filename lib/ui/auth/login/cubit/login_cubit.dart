import 'package:movie_app/core/base/base_cubit.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/core/result/resources.dart';
import 'package:movie_app/data/repository/auth_repository.dart';
import 'package:movie_app/data/repository/auth_repository_implmentation.dart';
import 'package:movie_app/models/user_model.dart';
import 'package:movie_app/ui/auth/login/cubit/login_states.dart';

class LoginCubit
    extends BaseCubit<LoginStates, LoginAction, LoginNavigationAction> {
  final AuthRepository _authRepository;

  LoginCubit({AuthRepository? authRepository})
    : _authRepository = authRepository ?? AuthRepositoryImpl(),
      super(const LoginStates());

  @override
  Future<void> doAction(LoginAction action) async {
    switch (action) {
      case LoginWithEmailAction():
        await _loginWithEmail(action);
      case LoginWithGoogleAction():
        await _loginWithGoogle();
      case NavigateToRegisterAction():
        emitNavigation(NavigateToRegisterScreen());
      case NavigateToForgetPasswordAction():
        emitNavigation(NavigateToForgetPasswordScreen());
    }
  }

  Future<void> _loginWithEmail(LoginWithEmailAction action) async {
    if (state.isAnyLoading) return;
    emit(state.copyWith(loginResource: const Resources.loading()));
    final result = await _authRepository.loginWithEmail(
      email: action.email,
      password: action.password,
    );
    switch (result) {
      case Success<UserModel>():
        emit(
          state.copyWith(loginResource: Resources.success(data: result.data)),
        );
        emitNavigation(NavigateToHomeScreen());
      case Failure<UserModel>():
        emit(
          state.copyWith(
            loginResource: Resources.failure(
              exception: result.exception,
              message: result.message,
            ),
          ),
        );
        emitNavigation(ShowLoginErrorToast(result.exception));
    }
  }

  Future<void> _loginWithGoogle() async {
    if (state.isAnyLoading) return;
    emit(state.copyWith(googleLoginResource: const Resources.loading()));
    final result = await _authRepository.loginWithGoogle();
    switch (result) {
      case Success<UserModel?>():
        if (result.data == null) {
          emit(state.copyWith(googleLoginResource: const Resources.initial()));
          return;
        }
        emit(
          state.copyWith(
            googleLoginResource: Resources.success(data: result.data),
          ),
        );
        emitNavigation(NavigateToHomeScreen());
      case Failure<UserModel?>():
        emit(
          state.copyWith(
            googleLoginResource: Resources.failure(
              exception: result.exception,
              message: result.message,
            ),
          ),
        );
        emitNavigation(ShowLoginErrorToast(result.exception));
    }
  }
}
