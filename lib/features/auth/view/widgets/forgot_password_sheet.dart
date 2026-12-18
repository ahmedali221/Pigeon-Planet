import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/whatsapp_contact_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../support/model/repositories/support_repository.dart';
import '../../viewmodel/forgot_password_cubit.dart';

/// "Forgot password?" → explains the reset goes through the support team and
/// opens a WhatsApp chat with the company number.
Future<void> showForgotPasswordSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider(
      create: (_) => ForgotPasswordCubit(sl<SupportRepository>())..load(),
      child: const _ForgotPasswordSheet(),
    ),
  );
}

class _ForgotPasswordSheet extends StatelessWidget {
  const _ForgotPasswordSheet();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l.forgotPasswordSheetTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l.forgotPasswordSheetBody,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
              builder: (context, state) {
                switch (state.status) {
                  case ForgotPasswordStatus.loading:
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  case ForgotPasswordStatus.unavailable:
                    return Text(
                      l.forgotPasswordContactUnavailable,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.error,
                      ),
                    );
                  case ForgotPasswordStatus.ready:
                    return WhatsAppContactButton(
                      phone: state.whatsappPhone!,
                      label: l.forgotPasswordWhatsappButton,
                      prefillMessage: l.forgotPasswordWhatsappMessage,
                    );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
