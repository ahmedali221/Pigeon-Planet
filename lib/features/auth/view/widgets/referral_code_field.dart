import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../referrals/viewmodel/referral_inviter_cubit.dart';
import 'app_text_field.dart';

/// Optional invite-code box on the sign-up forms. Pre-filled when the user came
/// in through an invite link; left empty when they sign up on their own. Shows
/// who the code belongs to once it looks complete.
class ReferralCodeField extends StatefulWidget {
  final TextEditingController controller;

  const ReferralCodeField({super.key, required this.controller});

  @override
  State<ReferralCodeField> createState() => _ReferralCodeFieldState();
}

class _ReferralCodeFieldState extends State<ReferralCodeField> {
  static final _pattern = RegExp(r'^[A-Za-z0-9]{4,32}$');

  late final ReferralInviterCubit _cubit = sl<ReferralInviterCubit>();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    _check(immediately: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.controller.removeListener(_onChanged);
    _cubit.close();
    super.dispose();
  }

  void _onChanged() => _check();

  void _check({bool immediately = false}) {
    _debounce?.cancel();
    final code = widget.controller.text.trim();
    if (!_pattern.hasMatch(code)) {
      _cubit.clear();
      return;
    }
    if (immediately) {
      _cubit.check(code);
    } else {
      _debounce = Timer(
        const Duration(milliseconds: 500),
        () => _cubit.check(code),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: localizedText(
            ar: 'كود الدعوة (اختياري)',
            en: 'Invite code (optional)',
          ),
          hint: localizedText(
            ar: 'أدخل كود الدعوة إن كان معك',
            en: 'Enter an invite code if you have one',
          ),
          controller: widget.controller,
          autocorrect: false,
          enableSuggestions: false,
          validator: (value) {
            final code = (value ?? '').trim();
            if (code.isEmpty || _pattern.hasMatch(code)) return null;
            return localizedText(
              ar: 'كود الدعوة غير صحيح',
              en: 'Invalid invite code',
            );
          },
        ),
        BlocBuilder<ReferralInviterCubit, ReferralInviterState>(
          bloc: _cubit,
          builder: (context, state) {
            switch (state.status) {
              case InviterLookup.found:
                return _Hint(
                  icon: Icons.check_circle_rounded,
                  color: AppColors.success,
                  text: localizedText(
                    ar: 'دعوة من ${state.inviterName}',
                    en: 'Invited by ${state.inviterName}',
                  ),
                );
              case InviterLookup.notFound:
                return _Hint(
                  icon: Icons.error_outline_rounded,
                  color: AppColors.error,
                  text: localizedText(
                    ar: 'هذا الكود غير صالح أو منتهي أو مستخدم',
                    en: 'This code is invalid, expired or already used',
                  ),
                );
              case InviterLookup.idle:
              case InviterLookup.checking:
                return const SizedBox.shrink();
            }
          },
        ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _Hint({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 12, color: color)),
          ),
        ],
      ),
    );
  }
}
