import 'package:firebase_auth/firebase_auth.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/data/repository/profile_repository.dart';
import 'package:movie_app/firebase/auth_service.dart';
import 'package:movie_app/models/user_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final AuthService _authService;

  ProfileRepositoryImpl({AuthService? authService})
    : _authService = authService ?? AuthService();

  @override
  Future<ApiResult<UserModel>> getProfile() {
    return _safeCall(_authService.getCurrentUserProfile);
  }

  @override
  Future<ApiResult<UserModel>> updateProfile({
    required String name,
    required String phone,
    required int avatarIndex,
  }) {
    return _safeCall(
      () => _authService.updateProfile(
        name: name,
        phone: phone,
        avatarIndex: avatarIndex,
      ),
    );
  }

  @override
  Future<ApiResult<void>> sendPasswordResetEmail() {
    return _safeCall(_authService.sendCurrentUserPasswordResetEmail);
  }

  @override
  Future<ApiResult<void>> signOut() {
    return _safeCall(_authService.signOut);
  }

  @override
  Future<ApiResult<void>> deleteAccount() {
    return _safeCall(_authService.deleteAccount);
  }

  Future<ApiResult<T>> _safeCall<T>(Future<T> Function() call) async {
    try {
      final data = await call();
      return Success<T>(data);
    } on FirebaseAuthException catch (e) {
      return Failure<T>(
        exception: _mapFirebaseAuthException(e),
        message: e.message,
      );
    } on FirebaseException catch (e) {
      final error = e.code == 'unavailable'
          ? NetworkError(message: e.message)
          : UnknownError(message: e.message, cause: e);
      return Failure<T>(exception: error, message: e.message);
    } catch (e) {
      return Failure<T>(
        exception: UnknownError(message: e.toString(), cause: e),
        message: e.toString(),
      );
    }
  }

  Errors _mapFirebaseAuthException(FirebaseAuthException e) {
    if (e.code == 'network-request-failed') {
      return NetworkError(message: e.message);
    }
    final code = switch (e.code) {
      'user-not-found' => AuthErrorCode.userNotFound,
      'invalid-email' => AuthErrorCode.invalidEmail,
      'user-disabled' => AuthErrorCode.userDisabled,
      'too-many-requests' => AuthErrorCode.tooManyRequests,
      'operation-not-allowed' => AuthErrorCode.operationNotAllowed,
      'requires-recent-login' => AuthErrorCode.requiresRecentLogin,
      _ => AuthErrorCode.unknown,
    };
    return AuthError(code, message: e.message);
  }
}
