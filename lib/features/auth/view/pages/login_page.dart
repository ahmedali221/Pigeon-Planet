import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_countries.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/ppw_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../viewmodel/auth_bloc.dart';
import '../widgets/app_text_field.dart';
import '../widgets/forgot_password_sheet.dart';
import '../widgets/phone_number_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _DemoAccount {
  const _DemoAccount({
    required this.label,
    required this.phone,
    required this.role,
  });
  final String label;
  final String phone;
  final String role;
}

// The seed_full demo accounts (seller1/2/5, password Test@1234) on the
// live backend (server2, 72.61.110.101). Each has both a Seller room and a
// Customer profile; login lands on whichever profile is currently active.
List<_DemoAccount> _demoAccounts(AppLocalizations l) => [
  _DemoAccount(
    label: l.egpigeonsPigeons(l.buyerRole),
    phone: '+201000000001',
    role: 'customer',
  ),
  _DemoAccount(
    label: l.gulfWings(l.buyerRole),
    phone: '+201000000002',
    role: 'customer',
  ),
  _DemoAccount(
    label: l.dohaPigeons(l.buyerRole),
    phone: '+201000000005',
    role: 'customer',
  ),
  _DemoAccount(
    label: l.egpigeonsPigeons2(l.sellerRole),
    phone: '+201000000001',
    role: 'seller',
  ),
  _DemoAccount(
    label: l.gulfWings2(l.sellerRole),
    phone: '+201000000002',
    role: 'seller',
  ),
  _DemoAccount(
    label: l.dohaPigeons2(l.sellerRole),
    phone: '+201000000005',
    role: 'seller',
  ),
];

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  // Demo credentials are prefilled in debug builds only — never ship them in release.
  final _phoneCtrl = TextEditingController(
    text: kDebugMode ? '1000000001' : '',
  );
  static const _lastCountryKey = 'login_last_country';
  AppCountry? _phoneCountry = AppCountries.byCode('EG');
  final _passwordCtrl = TextEditingController(
    text: kDebugMode ? 'Test@1234' : '',
  );

  @override
  void initState() {
    super.initState();
    _restoreLastCountry();
  }

  /// Remembers the country picked on the previous login so a returning user
  /// only types their local number — same experience as sign-up.
  Future<void> _restoreLastCountry() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_lastCountryKey);
    final saved = code == null ? null : AppCountries.byCode(code);
    if (saved != null && mounted) setState(() => _phoneCountry = saved);
  }

  void _fillDemo(_DemoAccount account) {
    // Demo numbers are stored as E.164; split them into dial code + local part.
    AppCountry? match;
    for (final c in AppCountries.all) {
      if (account.phone.startsWith(c.dialCode) &&
          (match == null || c.dialCode.length > match.dialCode.length)) {
        match = c;
      }
    }
    setState(() {
      if (match != null) {
        _phoneCountry = match;
        _phoneCtrl.text = account.phone.substring(match.dialCode.length);
      } else {
        _phoneCtrl.text = account.phone;
      }
    });
    _passwordCtrl.text = 'Test@1234';
  }

  /// Builds the E.164 number sent to the backend. A user who still types the
  /// full "+code" number keeps working; otherwise the picked country's dial
  /// code is prepended and a leading zero is dropped.
  String _fullPhone() {
    final raw = _phoneCtrl.text.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (raw.startsWith('+')) return raw;
    if (raw.startsWith('00')) return '+${raw.substring(2)}';
    final local = raw.replaceFirst(RegExp(r'^0+'), '');
    return '${_phoneCountry?.dialCode ?? '+20'}$local';
  }

  String? _validatePhone(String? value) {
    final l = AppLocalizations.of(context);
    if (value == null || value.trim().isEmpty) return l.fieldRequiredError;
    if (!RegExp(r'^\+\d{7,14}$').hasMatch(_fullPhone())) {
      return l.invalidPhoneError;
    }
    return null;
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    final country = _phoneCountry;
    if (country != null) {
      SharedPreferences.getInstance().then(
        (prefs) => prefs.setString(_lastCountryKey, country.code),
      );
    }
    context.read<AuthBloc>().add(
      AuthLoginRequested(
        phoneNumber: _fullPhone(),
        password: _passwordCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: BlocConsumer<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is AuthSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l.loginSuccess),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  context.go(AppRoutes.home);
                }
                if (state is AuthFailure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.error,
                    ),
                  );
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.appName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l.login,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l.welcomeBack,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),

                        const SizedBox(height: 32),

                        PhoneNumberField(
                          controller: _phoneCtrl,
                          country: _phoneCountry,
                          onCountryChanged: (c) =>
                              setState(() => _phoneCountry = c),
                          validator: _validatePhone,
                        ),

                        const SizedBox(height: 18),

                        AppPasswordField(
                          label: l.password,
                          hint: l.passwordHint,
                          controller: _passwordCtrl,
                          validator: AppValidators.requiredField(context),
                        ),

                        const SizedBox(height: 12),

                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () => showForgotPasswordSheet(context),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              l.forgotPassword,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        PpwSubmitButton(
                          isLoading: isLoading,
                          label: l.login,
                          onPressed: () => _submit(context),
                        ),

                        const SizedBox(height: 24),

                        if (kDebugMode) ...[
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  l.demoAccountsLabel,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: _demoAccounts(l).map((account) {
                              return OutlinedButton(
                                onPressed: () => _fillDemo(account),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  textStyle: const TextStyle(fontSize: 12),
                                ),
                                child: Text(account.label),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 20),
                        ],

                        Center(
                          child: Text.rich(
                            TextSpan(
                              text: '${l.noAccount} ',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                              children: [
                                WidgetSpan(
                                  child: GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Text(
                                      l.createNewAccount,
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
