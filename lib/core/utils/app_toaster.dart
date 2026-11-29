import 'package:flutter/material.dart';

abstract final class AppToaster {
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void showSuccess(String message) {
    _show(message: message, isError: false);
  }

  static void showError(String message) {
    _show(message: message, isError: true);
  }

  static void _show({required String message, required bool isError}) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    final theme = Theme.of(messenger.context);
    final backgroundColor = isError ? theme.colorScheme.error : theme.colorScheme.primary;
    final textColor = isError ? theme.colorScheme.onError : theme.colorScheme.onPrimary;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(color: textColor)),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          duration: Duration(milliseconds: 3500),
        ),
      );
  }
}
