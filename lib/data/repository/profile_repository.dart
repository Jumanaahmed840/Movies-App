import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/models/user_model.dart';

abstract interface class ProfileRepository {
  Future<ApiResult<UserModel>> getProfile();

  Future<ApiResult<UserModel>> updateProfile({
    required String name,
    required String phone,
    required int avatarIndex,
  });

  Future<ApiResult<void>> sendPasswordResetEmail();

  Future<ApiResult<void>> signOut();

  Future<ApiResult<void>> deleteAccount();
}
