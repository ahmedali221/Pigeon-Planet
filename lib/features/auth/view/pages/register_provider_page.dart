import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../../../core/constants/app_countries.dart';
import '../../../../core/services/referral_link_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/ppw_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../viewmodel/auth_bloc.dart';
import '../../../home/view/pages/home_page.dart';
import '../widgets/app_text_field.dart';
import '../widgets/avatar_picker_widget.dart';
import '../widgets/country_city_picker.dart';
import '../widgets/currency_picker_field.dart';
import '../widgets/phone_number_field.dart';
import '../widgets/referral_code_field.dart';
import '../widgets/register_header.dart';

class RegisterProviderPage extends StatefulWidget {
  const RegisterProviderPage({super.key});

  @override
  State<RegisterProviderPage> createState() => _RegisterProviderPageState();
}

class _RegisterProviderPageState extends State<RegisterProviderPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _loftNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  // Pre-filled when the user arrived through an invite link.
  final _referralCtrl = TextEditingController(
    text: ReferralLinkService.pending.value ?? '',
  );

  String _country = '';
  AppCountry? _phoneCountry;
  String? _currency;
  String? _avatarPath;
  bool _agreedToTerms = false;

  void _onAddressCountryChanged(String countryCode, String city) {
    final country = AppCountries.all.firstWhere(
      (c) => c.code == countryCode,
      orElse: () => AppCountries.all.first,
    );
    final oldCountry = _country;
    setState(() {
      _country = countryCode;
      if (_phoneCountry == null || _phoneCountry!.code == oldCountry) {
        _phoneCountry = country;
      }
    });
  }

  void _onPhoneCountryChanged(AppCountry country) {
    setState(() => _phoneCountry = country);
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _loftNameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _referralCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    if (_country.isEmpty) {
      _showError(context, l.country);
      return;
    }
    if (_phoneCountry == null || _phoneCountry!.code != _country) {
      _showError(context, l.phoneCountryMismatchError);
      return;
    }
    if (_currency == null || _currency!.isEmpty) {
      _showError(context, l.currency);
      return;
    }
    if (!_agreedToTerms) {
      _showError(context, l.mustAgreeToTerms);
      return;
    }

    context.read<AuthBloc>().add(
      AuthRegisterProviderRequested(
        username: _usernameCtrl.text.trim(),
        loftName: _loftNameCtrl.text.trim(),
        phoneNumber: '${_phoneCountry!.dialCode}${_phoneCtrl.text.trim()}',
        password: _passwordCtrl.text.trim(),
        country: _country,
        currency: _currency!,
        avatarPath: _avatarPath,
        referralCode: _referralCtrl.text.trim(),
      ),
    );
  }

  void _showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PPWAppBar(
        title: l.sellerMode,
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l.registerSuccess),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => HomePage()),
                  (_) => false,
                );
              }
              if (state is AuthFailure) {
                _showError(context, state.message);
              }
            },
            builder: (context, state) {
              final isLoading = state is AuthLoading;
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      RegisterHeader(
                        icon: Icons.work_rounded,
                        color: AppColors.orange,
                        title: l.sellerMode,
                        subtitle: l.serviceProviderSubtitle,
                      ),

                      const SizedBox(height: 20),

                      AvatarPickerWidget(
                        onChanged: (path) => setState(() => _avatarPath = path),
                      ),

                      const SizedBox(height: 20),

                      AppTextField(
                        label: l.username,
                        hint: l.usernameHint,
                        helperText: l.usernameHelper,
                        controller: _usernameCtrl,
                        keyboardType: TextInputType.text,
                        validator: AppValidators.username(context),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),

                      const SizedBox(height: 16),

                      AppTextField(
                        label: l.sellerLoftNameLabel,
                        hint: l.sellerLoftNameHint,
                        helperText: l.sellerLoftNameHelper,
                        controller: _loftNameCtrl,
                        keyboardType: TextInputType.text,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l.sellerLoftNameRequiredError
                            : null,
                      ),

                      const SizedBox(height: 16),

                      PhoneNumberField(
                        controller: _phoneCtrl,
                        country: _phoneCountry,
                        onCountryChanged: _onPhoneCountryChanged,
                        validator: AppValidators.localPhoneDigits(context),
                      ),

                      const SizedBox(height: 16),

                      CountryCityPicker(onChanged: _onAddressCountryChanged),

                      const SizedBox(height: 16),

                      CurrencyPickerField(
                        value: _currency,
                        onChanged: (currency) =>
                            setState(() => _currency = currency),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: 6),
                        child: Text(
                          localizedText(
                            ar: 'تنبيه: لا يمكن تغيير عملة الحساب لاحقاً. يمكنك اختيار عملة مختلفة لكل مزاد على حدة.',
                            en: 'Note: the account currency cannot be changed later. You can still pick a different currency per auction.',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      AppPasswordField(
                        label: l.password,
                        hint: l.passwordHint,
                        helperText: l.passwordHelper,
                        controller: _passwordCtrl,
                        validator: AppValidators.password(
                          context,
                          getUsername: () => _usernameCtrl.text,
                        ),
                      ),

                      const SizedBox(height: 16),

                      AppPasswordField(
                        label: l.confirmPassword,
                        hint: l.confirmPasswordHint,
                        helperText: l.confirmPasswordHelper,
                        controller: _confirmPasswordCtrl,
                        validator: AppValidators.confirmPassword(
                          context,
                          () => _passwordCtrl.text,
                        ),
                      ),

                      const SizedBox(height: 16),

                      ReferralCodeField(controller: _referralCtrl),

                      const SizedBox(height: 20),

                      TermsCheckbox(
                        value: _agreedToTerms,
                        onChanged: (v) =>
                            setState(() => _agreedToTerms = v ?? false),
                      ),

                      const SizedBox(height: 24),

                      PpwSubmitButton(
                        isLoading: isLoading,
                        label: l.register,
                        onPressed: () => _submit(context),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
