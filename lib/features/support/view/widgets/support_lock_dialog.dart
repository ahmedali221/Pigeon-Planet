import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';
import '../pages/support_page.dart';

Future<void> showSupportLockDialog(
  BuildContext context, {
  required String message,
}) {
  final l = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(
        Icons.lock_outline_rounded,
        color: AppColors.primary,
        size: 32,
      ),
      title: Text(l.sellerChangesLockedTitle),
      content: Text(message, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l.back),
        ),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(dialogContext);
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SupportPage()));
          },
          icon: const Icon(Icons.support_agent_rounded, size: 18),
          label: Text(l.contactUs),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    ),
  );
}
