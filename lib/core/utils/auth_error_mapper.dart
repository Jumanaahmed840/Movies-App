import 'package:flutter/material.dart';
import 'package:movie_app/core/result/errors.dart';
import 'package:movie_app/l10n/app_localizations.dart';

String localizeAuthError(BuildContext context, Errors error) {
  final l10n = AppLocalizations.of(context)!;
  return switch (error) {
    NetworkError() => l10n.authNetworkError,
    UnknownError() => l10n.authUnknownError,
    AuthError(:final code) => _mapAuthCode(l10n, code),
  };
}

String _mapAuthCode(AppLocalizations l10n, AuthErrorCode code) {
  return switch (code) {
    AuthErrorCode.userNotFound => l10n.authUserNotFound,
    AuthErrorCode.wrongPassword => l10n.authWrongPassword,
    AuthErrorCode.invalidCredential => l10n.authInvalidCredential,
    AuthErrorCode.emailAlreadyInUse => l10n.authEmailAlreadyInUse,
    AuthErrorCode.weakPassword => l10n.authWeakPassword,
    AuthErrorCode.invalidEmail => l10n.invalidEmail,
    AuthErrorCode.userDisabled => l10n.authUserDisabled,
    AuthErrorCode.tooManyRequests => l10n.authTooManyRequests,
    AuthErrorCode.operationNotAllowed => l10n.authOperationNotAllowed,
    AuthErrorCode.googleSignInFailed => l10n.authGoogleSignInFailed,
    AuthErrorCode.requiresRecentLogin => l10n.authRequiresRecentLogin,
    AuthErrorCode.unknown => l10n.authUnknownError,
  };
}
