import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/repositories/support_repository.dart';
import '../../viewmodel/support_cubit.dart';
import '../../viewmodel/support_state.dart';

class SupportPage extends StatelessWidget {
  final String? initialMessage;

  const SupportPage({super.key, this.initialMessage});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SupportCubit(repository: sl<SupportRepository>())..loadContact(),
      child: _SupportView(initialMessage: initialMessage),
    );
  }
}

class _SupportView extends StatefulWidget {
  final String? initialMessage;

  const _SupportView({this.initialMessage});

  @override
  State<_SupportView> createState() => _SupportViewState();
}

class _SupportViewState extends State<_SupportView> {
  late final TextEditingController _messageCtrl;

  @override
  void initState() {
    super.initState();
    _messageCtrl = TextEditingController(text: widget.initialMessage ?? '');
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _call(String phone) => _launch('tel:$phone');

  void _whatsapp(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
    final message = _messageCtrl.text.trim();
    final query = message.isEmpty ? '' : '?text=${Uri.encodeComponent(message)}';
    _launch('https://wa.me/$digits$query');
  }

  void _send(BuildContext context) {
    final body = _messageCtrl.text.trim();
    if (body.isEmpty) return;
    context.read<SupportCubit>().sendMessage(body);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SupportCubit, SupportState>(
      listenWhen: (p, c) =>
          p.status != c.status &&
          (c.status == SupportStatus.submitted ||
              (c.status == SupportStatus.error && c.errorMessage != null)),
      listener: (context, state) {
        if (state.status == SupportStatus.submitted) {
          _messageCtrl.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.messageSentSuccess),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<SupportCubit>().resetSubmitted();
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final phone = state.contact?.phoneNumber;
        final submitting = state.status == SupportStatus.submitting;
        final loading =
            state.status == SupportStatus.loading ||
            state.status == SupportStatus.initial;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(title: l10n.irpaSupport, showCartAction: false),
          body: loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Header card
                    _HeaderCard(hint: l10n.irpaSupportHint),
                    const SizedBox(height: 16),

                    // Call & WhatsApp actions
                    _ContactActionsCard(
                      phone: phone,
                      callLabel: l10n.callAction,
                      whatsappLabel: l10n.whatsappAction,
                      onCall: phone != null ? () => _call(phone) : null,
                      onWhatsApp: phone != null ? () => _whatsapp(phone) : null,
                    ),
                    const SizedBox(height: 16),

                    // Message form card
                    _MessageCard(
                      controller: _messageCtrl,
                      hint: l10n.writeYourQuestion,
                      buttonLabel: l10n.sendToTeam,
                      submitting: submitting,
                      onSend: () => _send(context),
                    ),

                    if (phone != null) ...[
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          phone,
                          style: const TextStyle(
                            color: AppColors.textHint,
                            fontSize: 12,
                            letterSpacing: 1.0,
                          ),
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                    ],

                    if (state.status == SupportStatus.error &&
                        phone == null) ...[
                      const SizedBox(height: 32),
                      Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.headset_off_outlined,
                              size: 48,
                              color: AppColors.textHint,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.noSupportContact,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String hint;

  const _HeaderCard({required this.hint});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.headset_mic_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              hint,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactActionsCard extends StatelessWidget {
  final String? phone;
  final String callLabel;
  final String whatsappLabel;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;

  const _ContactActionsCard({
    required this.phone,
    required this.callLabel,
    required this.whatsappLabel,
    required this.onCall,
    required this.onWhatsApp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // WhatsApp — filled primary
          Expanded(
            child: _ContactButton(
              label: whatsappLabel,
              icon: Icons.chat_bubble_outline_rounded,
              filled: true,
              onTap: onWhatsApp,
            ),
          ),
          const SizedBox(width: 12),
          // Call — outlined
          Expanded(
            child: _ContactButton(
              label: callLabel,
              icon: Icons.phone_outlined,
              filled: false,
              onTap: onCall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback? onTap;

  const _ContactButton({
    required this.label,
    required this.icon,
    required this.filled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.4 : 1.0,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: filled ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: filled ? null : Border.all(color: AppColors.primary),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: filled ? Colors.white : AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: filled ? Colors.white : AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String buttonLabel;
  final bool submitting;
  final VoidCallback onSend;

  const _MessageCard({
    required this.controller,
    required this.hint,
    required this.buttonLabel,
    required this.submitting,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: controller,
            enabled: !submitting,
            maxLines: 5,
            minLines: 4,
            textInputAction: TextInputAction.newline,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: AppColors.textHint,
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppColors.pageBackground,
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
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: submitting ? null : onSend,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    buttonLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
