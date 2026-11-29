import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/models/user_model.dart';

abstract interface class AuthRepository {
  Future<ApiResult<UserModel>> loginWithEmail({
    required String email,
    required String password,
  });

  Future<ApiResult<UserModel?>> loginWithGoogle();

  Future<ApiResult<UserModel>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required int avatarIndex,
  });

  Future<ApiResult<void>> sendPasswordResetEmail(String email);

  Future<ApiResult<void>> signOut();

  bool get isLoggedIn;
}
