import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/currency/currency_catalog.dart';
import '../../../../core/locale/locale_service.dart';
import '../../../../l10n/app_localizations.dart';

/// Explicit currency selector for seller signup — shows every currency in
/// [CurrencyCatalog.all] (already in the product-mandated display order,
/// with flags) so sellers pick their payout/listing currency instead of it
/// being silently guessed from their country.
class CurrencyPickerField extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const CurrencyPickerField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final currencies = CurrencyCatalog.all.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.payments_outlined, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              l.currency,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Text(' *', style: TextStyle(color: AppColors.error, fontSize: 14)),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value, // ignore: deprecated_member_use
          isExpanded: true,
          hint: Text(l.currencyHint),
          decoration: const InputDecoration(),
          items: currencies
              .map((c) => DropdownMenuItem(
                    value: c.code,
                    child: Text(
                      '${c.flag}  ${LocaleService.isArabic ? c.nameAr : c.nameEn}  (${c.code})',
                      textDirection: TextDirection.rtl,
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
