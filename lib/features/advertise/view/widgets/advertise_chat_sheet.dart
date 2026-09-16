import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/whatsapp_contact_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../support/model/repositories/support_repository.dart';
import '../../model/repositories/advertise_repository.dart';
import '../../viewmodel/advertise_cubit.dart';
import '../../viewmodel/advertise_state.dart';

Future<void> showAdvertiseChatSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider(
      create: (_) => AdvertiseCubit(
        repository: sl<AdvertiseRepository>(),
        supportRepository: sl<SupportRepository>(),
      )..loadWhatsappContact(),
      child: const _AdvertiseChatSheet(),
    ),
  );
}

class _AdvertiseChatSheet extends StatefulWidget {
  const _AdvertiseChatSheet();

  @override
  State<_AdvertiseChatSheet> createState() => _AdvertiseChatSheetState();
}

class _AdvertiseChatSheetState extends State<_AdvertiseChatSheet> {
  String? _pick;
  final _messageCtrl = TextEditingController();

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  List<({String icon, String text})> _options(AppLocalizations l10n) => [
    (icon: '🆕', text: l10n.advertiseChatOpt1),
    (icon: '💰', text: l10n.advertiseChatOpt2),
    (icon: '🔄', text: l10n.advertiseChatOpt3),
    (icon: '🎯', text: l10n.advertiseChatOpt4),
    (icon: '🖼️', text: l10n.advertiseChatOpt5),
    (icon: '✏️', text: l10n.advertiseChatOpt6),
  ];

  void _send(BuildContext context, AppLocalizations l10n) {
    final message = _messageCtrl.text.trim();
    if (_pick == null && message.isEmpty) return;
    final description = [
      ?_pick,
      if (message.isNotEmpty) message,
    ].join('\n');
    context.read<AdvertiseCubit>().submitInquiry(
      title: l10n.advertiseChatInquiryTitle,
      description: description,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AdvertiseCubit, AdvertiseState>(
      listenWhen: (p, c) => p.status != c.status && c.status == AdvertiseStatus.submitted,
      listener: (context, state) {
        Future.delayed(const Duration(milliseconds: 2400), () {
          if (context.mounted) Navigator.of(context).maybePop();
        });
      },
      builder: (context, state) {
        final submitting = state.status == AdvertiseStatus.submitting;
        final submitted = state.status == AdvertiseStatus.submitted;

        return DraggableScrollableSheet(
          initialChildSize: 0.62,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: submitted ? null : () => Navigator.of(context).maybePop(),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF3F4F6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 15, color: Color(0xFF6B7280)),
                          ),
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              l10n.advertiseChatTeamName,
                              style: const TextStyle(
                                color: AppColors.advertiseNavy,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              l10n.advertiseChatOnline,
                              style: const TextStyle(color: AppColors.advertiseGreen, fontSize: 10),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.advertiseGreen, Color(0xFF4E9651)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Text('📢', style: TextStyle(fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  Expanded(
                    child: submitted
                        ? _SentView(l10n: l10n)
                        : ListView(
                            controller: scrollController,
                            padding: const EdgeInsets.all(16),
                            children: [
                              Text(
                                l10n.advertiseChatPrompt,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              GridView.count(
                                crossAxisCount: 2,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 2.6,
                                children: _options(l10n)
                                    .map(
                                      (o) => _ChatOptionChip(
                                        icon: o.icon,
                                        text: o.text,
                                        selected: _pick == o.text,
                                        onTap: () => setState(() => _pick = o.text),
                                      ),
                                    )
                                    .toList(),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _messageCtrl,
                                minLines: 2,
                                maxLines: 4,
                                enabled: !submitting,
                                textAlign: TextAlign.start,
                                style: const TextStyle(fontSize: 14, color: AppColors.advertiseNavy),
                                decoration: InputDecoration(
                                  hintText: l10n.advertiseChatPlaceholder,
                                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.all(12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppColors.advertiseGreen),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: submitting ? null : () => _send(context, l10n),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.advertiseGreen,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        AppColors.advertiseGreen.withValues(alpha: 0.4),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                  icon: submitting
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.send, size: 15),
                                  label: Text(
                                    l10n.advertiseChatSend,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ),
                              ),
                              if (state.status == AdvertiseStatus.error &&
                                  state.errorMessage != null) ...[
                                const SizedBox(height: 10),
                                Text(
                                  state.errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: AppColors.error, fontSize: 12),
                                ),
                              ],
                              if (state.whatsappPhone != null &&
                                  state.whatsappPhone!.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                WhatsAppContactButton(
                                  phone: state.whatsappPhone!,
                                  label: l10n.contactViaWhatsapp,
                                  prefillMessage: [
                                    ?_pick,
                                    if (_messageCtrl.text.trim().isNotEmpty)
                                      _messageCtrl.text.trim(),
                                  ].join('\n'),
                                ),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ChatOptionChip extends StatelessWidget {
  final String icon;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  const _ChatOptionChip({
    required this.icon,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFECFDF3) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.advertiseGreen : const Color(0xFFF3F4F6),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: selected ? const Color(0xFF4E9651) : const Color(0xFF4B5563),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SentView extends StatelessWidget {
  final AppLocalizations l10n;
  const _SentView({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(color: Color(0xFFECFDF3), shape: BoxShape.circle),
          child: const Icon(Icons.check_circle, size: 36, color: AppColors.advertiseGreen),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.advertiseChatSentTitle,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.advertiseNavy),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.advertiseChatSentSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
        ),
      ],
    );
  }
}
