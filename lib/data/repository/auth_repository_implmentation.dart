import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:movie_app/core/result/api_result.dart';
import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/data/repository/auth_repository.dart';
import 'package:movie_app/firebase/auth_service.dart';
import 'package:movie_app/models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthService _authService;

  AuthRepositoryImpl({AuthService? authService})
    : _authService = authService ?? AuthService();

  @override
  bool get isLoggedIn => _authService.currentUser != null;

  @override
  Future<ApiResult<UserModel>> loginWithEmail({
    required String email,
    required String password,
  }) {
    return _safeCall(
      () => _authService.loginAccountWithEmailAndPassword(email, password),
    );
  }

  @override
  Future<ApiResult<UserModel?>> loginWithGoogle() {
    return _safeCall(_authService.signInWithGoogle);
  }

  @override
  Future<ApiResult<UserModel>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required int avatarIndex,
  }) {
    return _safeCall(
      () => _authService.createAccountWithEmailAndPassword(
        name: name,
        email: email,
        password: password,
        phone: phone,
        avatarIndex: avatarIndex,
      ),
    );
  }

  @override
  Future<ApiResult<void>> sendPasswordResetEmail(String email) {
    return _safeCall(() async {
      try {
        await _authService.forgetPassword(email);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') return;
        rethrow;
      }
    });
  }

  @override
  Future<ApiResult<void>> signOut() {
    return _safeCall(_authService.signOut);
  }

  Future<ApiResult<T>> _safeCall<T>(Future<T> Function() call) async {
    try {
      final data = await call();
      return Success<T>(data);
    } on FirebaseAuthException catch (e) {
      final error = _mapFirebaseAuthException(e);
      return Failure<T>(exception: error, message: e.message);
    } on GoogleSignInException catch (e) {
      return Failure<T>(
        exception: AuthError(
          AuthErrorCode.googleSignInFailed,
          message: e.description,
        ), message: e.description,
      );
    } on FirebaseException catch (e) {
      final error = e.code == 'unavailable' ? NetworkError(message: e.message) : UnknownError(message: e.message, cause: e);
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
      'wrong-password' => AuthErrorCode.wrongPassword,
      'invalid-credential' => AuthErrorCode.invalidCredential,
      'email-already-in-use' => AuthErrorCode.emailAlreadyInUse,
      'weak-password' => AuthErrorCode.weakPassword,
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
