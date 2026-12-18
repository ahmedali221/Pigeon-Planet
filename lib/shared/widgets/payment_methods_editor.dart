import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/currency/currency_cubit.dart';
import '../../core/locale/localized_text.dart';
import '../../core/utils/auction_labels.dart';
import '../../features/auth/viewmodel/auth_bloc.dart';
import '../../l10n/app_localizations.dart';

/// Rails that only work for Egyptian accounts.
const List<String> kEgyptPaymentMethodKeys = [
  'bank_transfer',
  'instapay',
  'cash_wallet',
];

/// Methods offered to sellers outside Egypt (InstaPay / cash wallets are not
/// usable there).
const List<String> kInternationalPaymentMethodKeys = [
  'bank_transfer',
  'paypal',
  'western_union',
  'usdt',
];

/// True when the active profile is an Egyptian account, so the Egypt-only
/// rails (InstaPay / cash wallet) apply. The profile currency decides — it is
/// locked to the profile country — and the phone dial code is only a fallback
/// until the currency loads. A seller living abroad with an Egyptian number
/// therefore still gets the international methods, matching the backend.
bool usesEgyptPaymentRails(BuildContext context) {
  final currency = context.watch<CurrencyCubit>().state.currencyCode;
  if (currency.isNotEmpty) return currency == 'EGP';
  final authState = context.read<AuthBloc>().state;
  return authState is! AuthSuccess ||
      authState.user.phoneNumber.startsWith('+20');
}

/// Seller-editable checklist of payment methods + account details, mirrors
/// the dashboard's PaymentMethodsFields so buyers see the same options the
/// seller configured when they created the listing.
class PaymentMethodsEditor extends StatelessWidget {
  final Map<String, String> value;
  final ValueChanged<Map<String, String>> onChanged;

  const PaymentMethodsEditor({
    super.key,
    required this.value,
    required this.onChanged,
  });

  void _setMethod(String key, bool checked, String text) {
    final next = Map<String, String>.from(value);
    if (checked) {
      next[key] = text;
    } else {
      next.remove(key);
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isEgypt = usesEgyptPaymentRails(context);
    final baseKeys =
        isEgypt ? kEgyptPaymentMethodKeys : kInternationalPaymentMethodKeys;
    // Keep any method already stored on an existing listing selectable.
    final keys = [...baseKeys, ...value.keys.where((k) => !baseKeys.contains(k))];
    return Column(
      children: [
        for (final key in keys)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => _setMethod(
                    key,
                    !value.containsKey(key),
                    value[key] ?? '',
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: value.containsKey(key),
                        activeColor: AppColors.primary,
                        onChanged: (checked) =>
                            _setMethod(key, checked ?? false, value[key] ?? ''),
                      ),
                      Text(
                        paymentMethodLabel(key, l),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (value.containsKey(key))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: TextFormField(
                      initialValue: value[key],
                      textAlign: TextAlign.start,
                      onChanged: (text) => _setMethod(key, true, text),
                      decoration: InputDecoration(
                        hintText: localizedText(
                          ar: 'بيانات الحساب',
                          en: 'Account details',
                        ),
                        hintStyle: const TextStyle(
                            color: AppColors.textHint, fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

Map<String, String> nonEmptyPaymentMethods(Map<String, String> methods) {
  final result = <String, String>{};
  for (final entry in methods.entries) {
    if (entry.value.trim().isNotEmpty) result[entry.key] = entry.value;
  }
  return result;
}
