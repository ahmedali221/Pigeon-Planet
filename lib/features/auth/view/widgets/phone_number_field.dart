import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_countries.dart';
import '../../../../l10n/app_localizations.dart';
import 'country_city_picker.dart' show pickCountrySheet;

/// Phone input with a tappable flag + dial-code prefix.
/// [controller] holds the LOCAL digits only (no "+", no dial code) —
/// the caller combines `country.dialCode + controller.text` at submit time.
class PhoneNumberField extends StatelessWidget {
  final TextEditingController controller;
  final AppCountry? country;
  final void Function(AppCountry country) onCountryChanged;
  final String? Function(String?)? validator;

  const PhoneNumberField({
    super.key,
    required this.controller,
    required this.country,
    required this.onCountryChanged,
    this.validator,
  });

  Future<void> _pick(BuildContext context) async {
    final picked = await pickCountrySheet(context);
    if (picked != null) onCountryChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.phoneNumber,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: TextInputType.phone,
          textAlign: TextAlign.start,
          decoration: InputDecoration(
            hintText: l.signupPhoneHint,
            helperText: l.signupPhoneHelper,
            helperMaxLines: 5,
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            prefixIcon: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _pick(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      country?.flag ?? '🏳️',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      country?.dialCode ?? '+',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Icon(
                      Icons.arrow_drop_down,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Container(width: 1, height: 20, color: AppColors.border),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
