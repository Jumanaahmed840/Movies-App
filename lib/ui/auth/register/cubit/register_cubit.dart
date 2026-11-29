import 'package:movie_app/core/base/base_cubit.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/core/result/resources.dart';
import 'package:movie_app/data/repository/auth_repository.dart';
import 'package:movie_app/data/repository/auth_repository_implmentation.dart';
import 'package:movie_app/models/user_model.dart';
import 'package:movie_app/ui/auth/register/cubit/register_states.dart';

class RegisterCubit
    extends
        BaseCubit<RegisterStates, RegisterAction, RegisterNavigationAction> {
  final AuthRepository _authRepository;

  RegisterCubit({AuthRepository? authRepository}): _authRepository = authRepository ?? AuthRepositoryImpl(), super(const RegisterStates());

  @override
  Future<void> doAction(RegisterAction action) async {
    switch (action) {
      case SelectAvatarAction():
        emit(state.copyWith(selectedAvatarIndex: action.avatarIndex));
      case RegisterUserAction():
        await _register(action);
      case NavigateToLoginAction():
        emitNavigation(NavigateToLoginScreen());
    }
  }

  Future<void> _register(RegisterUserAction action) async {
    if (state.registerResource.isLoading) return;
    emit(state.copyWith(registerResource: const Resources.loading()));
    final result = await _authRepository.register(
      name: action.name,
      email: action.email,
      password: action.password,
      phone: action.phone,
      avatarIndex: state.selectedAvatarIndex,
    );
    switch (result) {
      case Success<UserModel>():
        emit(state.copyWith(registerResource: Resources.success(data: result.data),),);
        emitNavigation(ShowRegisterSuccessToast(result.data?.name ?? ''));
        emitNavigation(NavigateToLoginScreen());
      case Failure<UserModel>():
        emit(state.copyWith(registerResource: Resources.failure(exception: result.exception, message: result.message,),),);
        emitNavigation(ShowRegisterErrorToast(result.exception));
    }
  }
}
