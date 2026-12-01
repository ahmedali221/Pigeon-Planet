import 'package:flutter/material.dart';

import '../../features/auth/viewmodel/auth_bloc.dart';
import '../../l10n/app_localizations.dart';
import '../constants/app_colors.dart';
import '../di/injection.dart';
import '../router/app_router.dart';

/// Shown when a read-only guest session tries an account-only action
/// (backend 403 `guest_restricted`). "Log in / Create account" ends the guest
/// session, which routes back to the welcome screen.
class GuestSignupDialog extends StatelessWidget {
  const GuestSignupDialog({super.key});

  static bool _isShowing = false;

  static Future<void> show() async {
    final context = AppRouter.rootNavigatorKey.currentContext;
    if (context == null || _isShowing) return;
    _isShowing = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (_) => const GuestSignupDialog(),
      );
    } finally {
      _isShowing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.guestRestrictedTitle),
      content: Text(l10n.guestRestrictedBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.guestNotNow),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
            sl<AuthBloc>().add(const AuthLogoutRequested());
          },
          child: Text(l10n.guestSignUpOrLogin),
        ),
      ],
    );
  }
}
