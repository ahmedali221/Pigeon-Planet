import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../locale/localized_text.dart';

/// Shown when a feature is gated behind a subscription add-on the current
/// user's active subscription doesn't include (e.g. AI pedigree-scan,
/// medication log). Offers a direct path to the subscription builder
/// instead of just failing silently or erroring after the fact.
class AddonRequiredDialog extends StatelessWidget {
  final String bodyAr;
  final String bodyEn;
  final VoidCallback onRequest;
  final String titleAr;
  final String titleEn;
  final String actionLabelAr;
  final String actionLabelEn;

  const AddonRequiredDialog({
    super.key,
    required this.bodyAr,
    required this.bodyEn,
    required this.onRequest,
    this.titleAr = 'ميزة غير متاحة في باقتك',
    this.titleEn = 'Not included in your package',
    this.actionLabelAr = 'اطلبها الآن',
    this.actionLabelEn = 'Request it now',
  });

  static Future<void> show(
    BuildContext context, {
    required String bodyAr,
    required String bodyEn,
    required VoidCallback onRequest,
    String titleAr = 'ميزة غير متاحة في باقتك',
    String titleEn = 'Not included in your package',
    String actionLabelAr = 'اطلبها الآن',
    String actionLabelEn = 'Request it now',
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => AddonRequiredDialog(
        bodyAr: bodyAr,
        bodyEn: bodyEn,
        onRequest: onRequest,
        titleAr: titleAr,
        titleEn: titleEn,
        actionLabelAr: actionLabelAr,
        actionLabelEn: actionLabelEn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.lock_outline_rounded, color: AppColors.primary, size: 32),
      title: Text(
        localizedText(ar: titleAr, en: titleEn),
        textAlign: TextAlign.center,
      ),
      content: Text(
        localizedText(ar: bodyAr, en: bodyEn),
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localizedText(ar: 'إلغاء', en: 'Cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: () {
            Navigator.of(context).pop();
            onRequest();
          },
          child: Text(localizedText(ar: actionLabelAr, en: actionLabelEn)),
        ),
      ],
    );
  }
}
