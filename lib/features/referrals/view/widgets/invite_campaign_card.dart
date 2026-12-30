import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/locale/locale_service.dart';
import '../../../../core/locale/localized_text.dart';
import '../../model/invite_campaign_model.dart';
import '../../viewmodel/invite_campaign_cubit.dart';

/// Home-screen section: "invite friends and win prizes". Hidden unless the
/// manager has switched it on and added at least one prize.
class InviteCampaignSection extends StatelessWidget {
  const InviteCampaignSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<InviteCampaignCubit>()..load(),
      child: BlocBuilder<InviteCampaignCubit, InviteCampaignState>(
        buildWhen: (p, c) =>
            p.campaign != c.campaign ||
            p.code != c.code ||
            p.creatingCode != c.creatingCode,
        builder: (context, state) {
          final campaign = state.campaign;
          if (campaign == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: _InviteCard(campaign: campaign, state: state),
          );
        },
      ),
    );
  }
}

String _number(int value) => NumberFormat.decimalPattern(
  LocaleService.isArabic ? 'ar' : 'en',
).format(value);

class _InviteCard extends StatelessWidget {
  final InviteCampaignModel campaign;
  final InviteCampaignState state;

  const _InviteCard({required this.campaign, required this.state});

  Future<void> _copy(BuildContext context) async {
    final code = await context.read<InviteCampaignCubit>().ensureCode();
    if (code == null || !context.mounted) return;
    await Clipboard.setData(ClipboardData(text: code.code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localizedText(ar: 'تم نسخ الكود', en: 'Code copied')),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _share(BuildContext context) async {
    final cubit = context.read<InviteCampaignCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final code = await cubit.ensureCode();
    if (code == null) {
      final error = cubit.state.errorMessage;
      if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    final link = code.shareUrl ?? '';
    final text = localizedText(
      ar: 'انضم إليّ في Pigeon Planet واستخدم كود الدعوة ${code.code}\n$link',
      en: 'Join me on Pigeon Planet and use invite code ${code.code}\n$link',
    );
    await SharePlus.instance.share(ShareParams(text: text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final locale = LocaleService.isArabic ? 'ar' : 'en';
    final prizes = [...campaign.prizes]
      ..sort((a, b) => a.rank.compareTo(b.rank));
    final code = state.code;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                        children: [
                          TextSpan(
                            text: localizedText(
                              ar: 'ادعُ أصدقاءك واربح ',
                              en: 'Invite friends & win ',
                            ),
                          ),
                          TextSpan(
                            text: localizedText(
                              ar: 'جوائز قيّمة',
                              en: 'great prizes',
                            ),
                            style: const TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      localizedText(
                        ar: 'كل دعوة مؤهلة تمنحك ${_number(campaign.pointsPerInvite)} نقطة',
                        en: 'Every qualified invite gives you ${_number(campaign.pointsPerInvite)} points',
                      ),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < prizes.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _PrizeTile(prize: prizes[i])),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _Stat(
                  value: _number(campaign.pointsPerInvite),
                  label: localizedText(ar: 'لكل دعوة', en: 'per invite'),
                  color: AppColors.primary,
                ),
                _Stat(
                  value: _number(campaign.balance),
                  label: localizedText(
                    ar: 'نقاط دعواتك',
                    en: 'your invite points',
                  ),
                  color: AppColors.orange,
                ),
                _Stat(
                  value: _number(campaign.qualifiedInvites),
                  label: localizedText(
                    ar: 'دعوة مؤهلة',
                    en: 'qualified invites',
                  ),
                  color: AppColors.textPrimary,
                ),
              ],
            ),
          ),
          if (campaign.pendingInvites > 0) ...[
            const SizedBox(height: 8),
            Text(
              localizedText(
                ar: '${_number(campaign.pendingInvites)} دعوة بانتظار تفعيل حساب صديقك',
                en: '${_number(campaign.pendingInvites)} invite(s) waiting for your friend\'s account to be activated',
              ),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          _Progress(campaign: campaign),
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                onTap: state.creatingCode ? null : () => _copy(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        code?.code.toUpperCase() ??
                            localizedText(ar: 'كودي', en: 'My code'),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          letterSpacing: 0.5,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(width: 8),
                      state.creatingCode
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.copy_rounded,
                              color: AppColors.textSecondary,
                              size: 18,
                            ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: state.creatingCode
                        ? null
                        : () => _share(context),
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        localizedText(
                          ar: 'شارك واكسب نقاط',
                          en: 'Share & earn points',
                        ),
                        maxLines: 1,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  localizedText(
                    ar: 'الترتيب حسب أعلى نقاط دعوات',
                    en: 'Ranked by most invite points',
                  ),
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 11,
                  ),
                ),
              ),
              if (campaign.endsAt != null)
                Text(
                  localizedText(
                    ar: 'تنتهي ${DateFormat.yMMMMd(locale).format(campaign.endsAt!)}',
                    en: 'Ends ${DateFormat.yMMMMd(locale).format(campaign.endsAt!)}',
                  ),
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrizeTile extends StatelessWidget {
  final InvitePrizeModel prize;

  const _PrizeTile({required this.prize});

  @override
  Widget build(BuildContext context) {
    final first = prize.rank == 1;
    final badgeColor = switch (prize.rank) {
      1 => AppColors.gold,
      2 => AppColors.textSecondary,
      _ => AppColors.orange,
    };
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: first ? AppColors.orange : AppColors.border),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 1.15,
                  child: Image.network(
                    prize.image,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (_, _, _) => Container(
                      color: AppColors.border,
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        color: AppColors.textHint,
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 4,
                end: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${prize.rank}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        first
                            ? Icons.workspace_premium_rounded
                            : Icons.emoji_events_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                    ],
                  ),
                ),
              ),
              if (prize.reached)
                PositionedDirectional(
                  bottom: 4,
                  start: 4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            prize.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _number(prize.pointsRequired),
            style: TextStyle(
              color: first ? AppColors.orange : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _Stat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  final InviteCampaignModel campaign;

  const _Progress({required this.campaign});

  @override
  Widget build(BuildContext context) {
    final next = campaign.nextPrizeName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                next == null
                    ? localizedText(
                        ar: 'وصلت إلى نقاط كل الجوائز',
                        en: 'You reached every prize',
                      )
                    : localizedText(
                        ar: 'تقدمك نحو $next',
                        en: 'Progress to $next',
                      ),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (next != null)
              Text(
                localizedText(
                  ar: 'متبقي ${_number(campaign.remainingPoints)} نقطة',
                  en: '${_number(campaign.remainingPoints)} points left',
                ),
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: campaign.progress,
            minHeight: 8,
            backgroundColor: AppColors.border,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ],
    );
  }
}
