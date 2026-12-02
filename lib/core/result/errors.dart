enum AuthErrorCode {
  userNotFound,
  wrongPassword,
  invalidCredential,
  emailAlreadyInUse,
  weakPassword,
  invalidEmail,
  userDisabled,
  tooManyRequests,
  operationNotAllowed,
  googleSignInFailed,
  requiresRecentLogin,
  unknown,
}

sealed class Errors {
  final String? message;

  const Errors({this.message});
}

class AuthError extends Errors {
  final AuthErrorCode code;

  const AuthError(this.code, {super.message});
}

class NetworkError extends Errors {
  const NetworkError({super.message});
}

class UnknownError extends Errors {
  final Object? cause;

  const UnknownError({super.message, this.cause});
}
