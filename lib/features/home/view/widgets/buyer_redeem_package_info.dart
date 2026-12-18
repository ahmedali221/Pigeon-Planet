import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Buyers can't redeem points for a seller package from their own account:
/// seller packages belong to the seller profile and each profile has its own
/// points wallet. Instead of hiding the option, explain the path so the
/// buyer knows how to do it.
Future<void> showBuyerRedeemPackageInfo(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l.buyerRedeemPackageTitle),
      content: Text(l.buyerRedeemPackageMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l.close),
        ),
      ],
    ),
  );
}
