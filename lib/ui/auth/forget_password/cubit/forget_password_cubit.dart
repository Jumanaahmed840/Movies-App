import 'package:movie_app/core/base/base_cubit.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/core/result/resources.dart';
import 'package:movie_app/data/repository/auth_repository.dart';
import 'package:movie_app/data/repository/auth_repository_implmentation.dart';
import 'package:movie_app/ui/auth/forget_password/cubit/forget_password_states.dart';

class ForgetPasswordCubit
    extends BaseCubit<ForgetPasswordStates, ForgetPasswordAction, ForgetPasswordNavigationAction> {
  final AuthRepository _authRepository;

  ForgetPasswordCubit({AuthRepository? authRepository}): _authRepository = authRepository ?? AuthRepositoryImpl(), super(const ForgetPasswordStates());

  @override
  Future<void> doAction(ForgetPasswordAction action) async {
    switch (action) {
      case SendPasswordResetAction():await _sendPasswordReset(action.email);
    }
  }

  Future<void> _sendPasswordReset(String email) async {
    if (state.resetResource.isLoading) return;
    emit(state.copyWith(resetResource: const Resources.loading()));
    final result = await _authRepository.sendPasswordResetEmail(email);
    switch (result) {
      case Success<void>():emit(state.copyWith(resetResource: const Resources.success()));
        emitNavigation(ShowResetSuccessToast());
      case Failure<void>():
        emit(
          state.copyWith(
            resetResource: Resources.failure(
              exception: result.exception,
              message: result.message,
            ),
          ),
        );
        emitNavigation(ShowResetErrorToast(result.exception));
    }
  }
}
