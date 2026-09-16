import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/auction_labels.dart';
import '../../l10n/app_localizations.dart';

/// Buyer-facing single-choice list of the seller's configured payment
/// methods — mirrors the auction deposit flow's method tiles so buyers pick
/// one method (with its account details) before uploading proof.
class PaymentMethodSelector extends StatelessWidget {
  final Map<String, String> methods;
  final String? selected;
  final ValueChanged<String> onSelected;

  const PaymentMethodSelector({
    super.key,
    required this.methods,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        for (final entry in methods.entries)
          GestureDetector(
            onTap: () => onSelected(entry.key),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: selected == entry.key
                    ? AppColors.primaryLight
                    : AppColors.pageBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected == entry.key
                      ? AppColors.primary
                      : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    selected == entry.key
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected == entry.key
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          paymentMethodLabel(entry.key, l),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.end,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: entry.value));
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
