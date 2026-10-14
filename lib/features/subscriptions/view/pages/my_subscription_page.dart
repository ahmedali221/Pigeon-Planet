import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../model/add_on_model.dart';
import '../../model/other_profile_subscription_status_model.dart';
import '../../model/subscription_model.dart';
import '../../viewmodel/my_subscription_bloc.dart';
import '../../viewmodel/my_subscription_event.dart';
import '../../viewmodel/my_subscription_state.dart';
import 'backups_page.dart';
import 'subscription_builder_page.dart';

/// The profile's build-your-own pedigree subscription hub: active
/// entitlement (tier/expiry/add-ons), a pending-request banner with cancel,
/// and a "new subscription"/"renew" CTA into [SubscriptionBuilderPage].
/// Conditionally exposes "My Backups" and "Export to Excel" entry points
/// when the active subscription's add-ons include them.
class MySubscriptionPage extends StatelessWidget {
  const MySubscriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          MySubscriptionBloc(datasource: sl())
            ..add(MySubscriptionLoadRequested()),
      child: const _MySubscriptionView(),
    );
  }
}

class _MySubscriptionView extends StatefulWidget {
  const _MySubscriptionView();

  @override
  State<_MySubscriptionView> createState() => _MySubscriptionViewState();
}

class _MySubscriptionViewState extends State<_MySubscriptionView> {
  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 14)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _shareExport(List<int> bytes) async {
    final fileName =
        'subscription_export_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    if (!mounted) return;
    final title = localizedText(ar: 'تصدير بيانات النسب', en: 'Pedigree data export');
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType:
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            name: fileName,
          ),
        ],
        fileNameOverrides: [fileName],
        text: title,
        title: title,
        subject: title,
      ),
    );
  }

  void _openBuilder(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SubscriptionBuilderPage()),
    );
  }

  void _openBackups(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BackupsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<MySubscriptionBloc, MySubscriptionState>(
      listenWhen: (prev, curr) =>
          (curr.cancelError != null && curr.cancelError != prev.cancelError) ||
          (curr.exportError != null && curr.exportError != prev.exportError) ||
          (curr.exportBytes != null && prev.exportBytes == null),
      listener: (context, state) {
        if (state.cancelError != null) {
          _showSnackBar(context, state.cancelError!, AppColors.error);
        }
        if (state.exportError != null) {
          _showSnackBar(context, state.exportError!, AppColors.error);
        }
        if (state.exportBytes != null) {
          _shareExport(state.exportBytes!);
          context.read<MySubscriptionBloc>().add(MySubscriptionExportHandled());
        }
      },
      builder: (context, state) {
        final bloc = context.read<MySubscriptionBloc>();
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0.5,
            showCartAction: false,
            titleWidget: Text(
              localizedText(ar: 'اشتراكي', en: 'My Subscription'),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
                onPressed: state.status == MySubscriptionStatus.loading
                    ? null
                    : () => bloc.add(MySubscriptionLoadRequested()),
              ),
            ],
          ),
          body: switch (state.status) {
            MySubscriptionStatus.loading ||
            MySubscriptionStatus.initial => const Center(
              child: CircularProgressIndicator(),
            ),
            MySubscriptionStatus.error => _ErrorView(
              message: state.errorMessage ?? l.errorOccurred8,
              onRetry: () => bloc.add(MySubscriptionLoadRequested()),
            ),
            MySubscriptionStatus.loaded => _buildLoaded(context, state, bloc),
          },
        );
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    MySubscriptionState state,
    MySubscriptionBloc bloc,
  ) {
    final active = state.active;
    final pending = state.pending;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (active != null)
          _ActiveSubscriptionCard(active: active)
        else
          _NoActiveSubscriptionBanner(
            otherProfileStatus: state.otherProfileStatus,
          ),
        const SizedBox(height: 16),
        if (pending != null) ...[
          _PendingSubscriptionBanner(
            pending: pending,
            cancelling: state.cancelling,
            onCancel: () =>
                bloc.add(MySubscriptionCancelRequested(pending.id)),
          ),
          const SizedBox(height: 16),
        ],
        if (active != null && active.hasAddon(AddOnCodes.cloudBackup)) ...[
          _EntryTile(
            icon: Icons.cloud_outlined,
            title: localizedText(ar: 'النسخ الاحتياطية', en: 'My Backups'),
            subtitle: localizedText(
              ar: 'إنشاء ومتابعة النسخ الاحتياطية لبياناتك',
              en: 'Create and track backups of your data',
            ),
            onTap: () => _openBackups(context),
          ),
          const SizedBox(height: 12),
        ],
        if (active != null && active.hasAddon(AddOnCodes.export)) ...[
          _EntryTile(
            icon: Icons.file_download_outlined,
            title: localizedText(ar: 'تصدير إلى Excel', en: 'Export to Excel'),
            subtitle: localizedText(
              ar: 'تنزيل بياناتك كملف Excel',
              en: 'Download your data as an Excel file',
            ),
            trailing: state.exporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            onTap: state.exporting
                ? null
                : () => bloc.add(MySubscriptionExportRequested()),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () => _openBuilder(context),
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: Text(
              active != null
                  ? localizedText(ar: 'تجديد الاشتراك', en: 'Renew subscription')
                  : localizedText(ar: 'اشتراك جديد', en: 'New subscription'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }
}

class _NoActiveSubscriptionBanner extends StatelessWidget {
  final OtherProfileSubscriptionStatusModel? otherProfileStatus;

  const _NoActiveSubscriptionBanner({this.otherProfileStatus});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.blueLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: AppColors.blue, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  localizedText(
                    ar: 'لا يوجد لديك اشتراك نشط حالياً',
                    en: 'You have no active subscription right now',
                  ),
                  style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
        if (otherProfileStatus?.hasActiveElsewhere ?? false) ...[
          const SizedBox(height: 10),
          _OtherProfilePackageNotice(status: otherProfileStatus!),
        ],
      ],
    );
  }
}

/// Tells the user their package lives on their OTHER account role — e.g.
/// they're browsing as a customer but the package is on their seller
/// account — so this isn't a "you never subscribed" dead end, and
/// activating one here still requires a separate subscription.
class _OtherProfilePackageNotice extends StatelessWidget {
  final OtherProfileSubscriptionStatusModel status;

  const _OtherProfilePackageNotice({required this.status});

  @override
  Widget build(BuildContext context) {
    final otherRoleName = status.otherIsSeller
        ? localizedText(ar: 'مقدم الخدمة', en: 'seller')
        : localizedText(ar: 'المشتري', en: 'customer');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.orangeLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.swap_horiz_rounded,
            color: AppColors.orange,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedText(
                    ar: 'لديك بالفعل باقة (${status.localizedPedigreeTierName ?? ''}) لكن على حساب $otherRoleName الخاص بك.',
                    en: 'You already have a package (${status.localizedPedigreeTierName ?? ''}), but on your $otherRoleName account.',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  localizedText(
                    ar: 'لتفعيل باقة على هذا الحساب، يجب الاشتراك بشكل منفصل — الباقات غير مشتركة بين الأدوار.',
                    en: 'To activate a package on this account, you need a separate subscription — packages aren\'t shared across roles.',
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveSubscriptionCard extends StatelessWidget {
  final SubscriptionModel active;

  const _ActiveSubscriptionCard({required this.active});

  String _formatDate(DateTime dt, AppLocalizations l10n) {
    final months = [
      l10n.ynayr,
      l10n.fbrayr,
      l10n.mars,
      l10n.abryl,
      l10n.mayw,
      l10n.ywnyw,
      l10n.ywlyw,
      l10n.aghsts,
      l10n.sbtmbr,
      l10n.aktwbr,
      l10n.nwfmbr,
      l10n.dysmbr,
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedCount = active.selectedTemplateIds.length;
    final limit = active.pedigreeTier.templateLimit;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  localizedText(
                    ar: 'باقتك الحالية: ${active.pedigreeTier.localizedName}',
                    en: 'Your active tier: ${active.pedigreeTier.localizedName}',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                context.dualPriceString(active.totalPriceValue, active.currency),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (active.pedigreeUnlimited)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.all_inclusive_rounded, color: Colors.white, size: 15),
                  const SizedBox(width: 6),
                  Text(
                    localizedText(
                      ar: 'عدد غير محدود من القوالب',
                      en: 'Unlimited templates',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizedText(
                    ar: 'القوالب المختارة',
                    en: 'Selected templates',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
                Text(
                  limit != null ? '$selectedCount / $limit' : '$selectedCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 10),
          if (active.hasUnlimitedBirdQuota)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.all_inclusive_rounded, color: Colors.white, size: 15),
                  const SizedBox(width: 6),
                  Text(
                    localizedText(
                      ar: 'عدد غير محدود من الطيور',
                      en: 'Unlimited birds',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizedText(
                    ar: 'رصيد الطيور (يدوي أو سحب ذكي)',
                    en: 'Bird quota (manual or smart-scan)',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${active.remainingBirdQuota ?? 0} / ${active.birdQuotaTotal ?? 0}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localizedText(
                  ar: 'شهادات السحب الذكي',
                  en: 'Smart-draw certificates',
                ),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
              Text(
                '${active.remainingSmartDrawQuota ?? 0} / ${active.smartDrawQuotaTotal ?? 0}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (active.expiresAt != null) ...[
            const SizedBox(height: 10),
            Text(
              localizedText(
                ar: 'تنتهي ${_formatDate(active.expiresAt!, l10n)}',
                en: 'Ending ${_formatDate(active.expiresAt!, l10n)}',
              ),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 11,
              ),
            ),
          ],
          if (active.addOns.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: active.addOns
                  .map(
                    (addon) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        addon.localizedName,
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _PendingSubscriptionBanner extends StatelessWidget {
  final SubscriptionModel pending;
  final bool cancelling;
  final VoidCallback onCancel;

  const _PendingSubscriptionBanner({
    required this.pending,
    required this.cancelling,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final hasProof =
        pending.paymentProof != null && pending.paymentProof!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.orangeLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  color: AppColors.orange,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizedText(
                        ar: 'بانتظار تفعيل المشرف',
                        en: 'Awaiting admin approval',
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pending.pedigreeTier.localizedName} • ${pending.durationPlan.localizedName}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.dualPriceString(
                        pending.totalPriceValue,
                        pending.currency,
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              cancelling
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.orange,
                      ),
                    )
                  : TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: AppColors.error.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context).cancel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: hasProof
                  ? AppColors.success.withValues(alpha: 0.08)
                  : AppColors.orange.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasProof
                    ? AppColors.success.withValues(alpha: 0.4)
                    : AppColors.orange.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  hasProof
                      ? Icons.check_circle_rounded
                      : Icons.upload_file_rounded,
                  color: hasProof ? AppColors.success : AppColors.orange,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  hasProof
                      ? AppLocalizations.of(context).tmIrfaqIthbatAldfa
                      : AppLocalizations.of(context).lmYrfqIthbatAldfa,
                  style: TextStyle(
                    fontSize: 11,
                    color: hasProof ? AppColors.success : AppColors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _EntryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textHint,
                ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(AppLocalizations.of(context).retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
