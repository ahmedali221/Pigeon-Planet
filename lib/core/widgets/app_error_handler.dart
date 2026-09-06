import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../error/error_message_resolver.dart';

/// Single, app-wide entry point for surfacing errors to the user. Always
/// prefers the real backend message (already localized to the current app
/// language by [resolveErrorMessage]) over a generic string, and shows it
/// with one consistent style everywhere instead of every page hand-rolling
/// its own `ScaffoldMessenger.showSnackBar`.
///
/// [messengerKey] is wired into `MaterialApp.router` so [show] also works
/// from places with no [BuildContext] at all (e.g. the global unauthorized
/// listener in `main.dart`, or a `runZonedGuarded` catch-all).
class AppErrorHandler {
  AppErrorHandler._();

  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// Shows [error]'s resolved message in a SnackBar. Pass [context] when
  /// available (e.g. from a `BlocListener`); otherwise the global
  /// [messengerKey] is used.
  static void show(Object error, {BuildContext? context}) {
    showMessage(resolveErrorMessage(error), context: context);
  }

  /// Shows an already-resolved [message] directly, for the rare case a
  /// caller has custom copy instead of a caught error object.
  static void showMessage(String message, {BuildContext? context}) {
    final messenger = context != null
        ? ScaffoldMessenger.maybeOf(context)
        : messengerKey.currentState;
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.error),
      );
  }
}
