import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../subscription/view/widgets/package_card.dart';
import '../../model/pedigree_package_model.dart';
import '../../viewmodel/pedigree_packages_bloc.dart';
import '../../viewmodel/pedigree_packages_event.dart';
import '../../viewmodel/pedigree_packages_state.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class PedigreePackagesPage extends StatelessWidget {
  const PedigreePackagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PedigreePackagesBloc(datasource: sl())
            ..add(PedigreePackagesLoadRequested()),
      child: _PedigreePackagesView(),
    );
  }
}

class _PedigreePackagesView extends StatefulWidget {
  const _PedigreePackagesView();

  @override
  State<_PedigreePackagesView> createState() => _PedigreePackagesViewState();
}

class _PedigreePackagesViewState extends State<_PedigreePackagesView> {
  int _selectedIndex = 0;

  ({IconData icon, Color color, Color light}) _style(int index) {
    const styles = [
      (
        icon: Icons.egg_outlined,
        color: AppColors.blue,
        light: AppColors.blueLight,
      ),
      (
        icon: Icons.workspace_premium_rounded,
        color: AppColors.primary,
        light: AppColors.primaryLight,
      ),
      (
        icon: Icons.emoji_events_rounded,
        color: AppColors.orange,
        light: AppColors.orangeLight,
      ),
    ];
    return styles[index % styles.length];
  }

  String _periodStr(int days) {
    if (days == 30) return AppLocalizations.of(context).shhr2;
    if (days == 60) return AppLocalizations.of(context).shhran;
    if (days % 30 == 0) return AppLocalizations.of(context).ashhr(days ~/ 30);
    return AppLocalizations.of(context).ywm3(days);
  }

  List<String> _features(PedigreePackageModel p) {
    final l = AppLocalizations.of(context);
    final lines = <String>[];
    if (p.description.isNotEmpty) {
      for (final line in p.description.split(RegExp(r'[\r\n]+'))) {
        final t = line.trim();
        if (t.isNotEmpty) lines.add(t);
      }
    }
    lines.add(l.pedigreePackagesQuotaFeature(p.monthlyPigeonLimit));
    if (p.isRedeemableWithPoints) {
      lines.add(l.redeemDiscountVoucherCta(p.pointCost!));
    }
    return lines;
  }

  Future<void> _handleSubscribe(
    BuildContext context,
    PedigreePackagesBloc bloc,
    PedigreePackageModel package,
  ) async {
    if (!package.isRedeemableWithPoints) {
      await _showProofSheet(context, bloc, package.id);
      return;
    }

    final usePoints = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppLocalizations.of(context).redeemPackageWithPointsBannerTitle,
        ),
        content: Text(
          AppLocalizations.of(
            context,
          ).confirmRedeemOfferMessage(package.pointCost!),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              AppLocalizations.of(context).manualPaymentWithProofOption,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(
              AppLocalizations.of(
                context,
              ).redeemDiscountVoucherCta(package.pointCost!),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (!context.mounted || usePoints == null) return;

    if (usePoints) {
      bloc.add(PedigreePackageRequestSubmitted(package.id, usePoints: true));
    } else {
      await _showProofSheet(context, bloc, package.id);
    }
  }

  Future<void> _showProofSheet(
    BuildContext context,
    PedigreePackagesBloc bloc,
    int packageId,
  ) async {
    PlatformFile? pickedFile;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ProofPickerSheet(
        onConfirm: (file) {
          pickedFile = file;
          Navigator.of(context).pop();
        },
      ),
    );
    if (!context.mounted) return;
    bloc.add(
      PedigreePackageRequestSubmitted(packageId, proofFile: pickedFile),
    );
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(fontSize: 14)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PedigreePackagesBloc, PedigreePackagesState>(
      listenWhen: (prev, curr) =>
          (curr.requestSuccess && !prev.requestSuccess) ||
          (curr.requestError != null && curr.requestError != prev.requestError),
      listener: (context, state) {
        if (state.requestSuccess) {
          _showSnackBar(context, AppLocalizations.of(context).no29, AppColors.success);
        } else if (state.requestError != null) {
          _showSnackBar(context, state.requestError!, AppColors.error);
        }
      },
      builder: (context, state) {
        final bloc = context.read<PedigreePackagesBloc>();
        final isRequesting = state.status == PedigreePackagesStatus.requesting;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0.5,
            showCartAction: false,
            titleWidget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(context).pedigreePackagesTitle,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  AppLocalizations.of(context).pedigreePackagesSubtitle,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.refresh_rounded,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
                onPressed: state.status == PedigreePackagesStatus.loading
                    ? null
                    : () => bloc.add(PedigreePackagesLoadRequested()),
              ),
            ],
          ),
          body: switch (state.status) {
            PedigreePackagesStatus.loading ||
            PedigreePackagesStatus.initial => Center(
              child: CircularProgressIndicator(),
            ),
            PedigreePackagesStatus.error => _ErrorView(
              message:
                  state.errorMessage ??
                  AppLocalizations.of(context).errorOccurred8,
              onRetry: () => bloc.add(PedigreePackagesLoadRequested()),
            ),
            _ => _buildLoaded(context, state, bloc, isRequesting),
          },
        );
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    PedigreePackagesState state,
    PedigreePackagesBloc bloc,
    bool isRequesting,
  ) {
    final l = AppLocalizations.of(context);

    if (state.packages.isEmpty && state.activePackage == null) {
      return Center(
        child: Text(
          l.pedigreePackagesEmptyCatalog,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (state.activePackage != null) ...[
          _ActivePedigreePackageBanner(active: state.activePackage!),
          SizedBox(height: 16),
        ] else ...[
          _NoActivePackageBanner(),
          SizedBox(height: 16),
        ],

        if (state.pendingPackage != null) ...[
          _PendingPedigreePackageBanner(pending: state.pendingPackage!),
          SizedBox(height: 16),
        ],

        ...state.packages.asMap().entries.map((entry) {
          final i = entry.key;
          final pkg = entry.value;
          final s = _style(i);
          return Padding(
            padding: EdgeInsets.only(
              bottom: i < state.packages.length - 1 ? 14 : 0,
            ),
            child: PlanCard(
              index: i,
              selectedIndex: _selectedIndex,
              onTap: () => setState(() => _selectedIndex = i),
              name: pkg.name,
              priceEgp: double.tryParse(pkg.price) ?? 0,
              period: _periodStr(pkg.activationPeriodDays),
              color: s.color,
              lightColor: s.light,
              icon: s.icon,
              features: _features(pkg),
              isLoading: isRequesting,
              onSubscribe: _selectedIndex == i
                  ? () => _handleSubscribe(context, bloc, pkg)
                  : null,
            ),
          );
        }),
      ],
    );
  }
}

class _NoActivePackageBanner extends StatelessWidget {
  const _NoActivePackageBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.blue, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).pedigreePackagesNoActiveMessage,
              style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingPedigreePackageBanner extends StatelessWidget {
  final PendingPedigreePackageModel pending;

  const _PendingPedigreePackageBanner({required this.pending});

  @override
  Widget build(BuildContext context) {
    final hasProof =
        pending.paymentProofUrl != null && pending.paymentProofUrl!.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: Offset(0, 2),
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
                child: Icon(
                  Icons.hourglass_top_rounded,
                  color: AppColors.orange,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).migratedText226,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      pending.packageName.isNotEmpty
                          ? pending.packageName
                          : AppLocalizations.of(context).bantzarTfaylAlmshrf,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: (hasProof || pending.paidWithPoints)
                  ? AppColors.success.withValues(alpha: 0.08)
                  : AppColors.orange.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: (hasProof || pending.paidWithPoints)
                    ? AppColors.success.withValues(alpha: 0.4)
                    : AppColors.orange.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  pending.paidWithPoints
                      ? Icons.monetization_on_rounded
                      : hasProof
                      ? Icons.check_circle_rounded
                      : Icons.upload_file_rounded,
                  color: (hasProof || pending.paidWithPoints)
                      ? AppColors.success
                      : AppColors.orange,
                  size: 14,
                ),
                SizedBox(width: 6),
                Text(
                  pending.paidWithPoints
                      ? AppLocalizations.of(context).paidWithPointsLabel
                      : hasProof
                      ? AppLocalizations.of(context).tmIrfaqIthbatAldfa
                      : AppLocalizations.of(context).lmYrfqIthbatAldfa,
                  style: TextStyle(
                    fontSize: 11,
                    color: (hasProof || pending.paidWithPoints)
                        ? AppColors.success
                        : AppColors.orange,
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

class _ActivePedigreePackageBanner extends StatelessWidget {
  final ActivePedigreePackageModel active;

  const _ActivePedigreePackageBanner({required this.active});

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
    final total = active.package.monthlyPigeonLimit;
    final remaining = active.remainingBirdQuota;
    final progress = total > 0 ? (remaining / total).clamp(0.0, 1.0) : 0.0;
    final isLow = progress < 0.25;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  localizedText(
                    ar: 'باقتك الحالية: ${active.package.name}',
                    en: 'Your active package: ${active.package.name}',
                  ),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.pedigreePackagesRemainingBirdsLabel,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
              Text(
                '$remaining / $total',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: AlwaysStoppedAnimation<Color>(
                isLow ? AppColors.orange : Colors.white,
              ),
            ),
          ),
          if (active.expiresAt != null) ...[
            SizedBox(height: 10),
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
          if (active.isExhausted) ...[
            SizedBox(height: 10),
            _WarningChip(text: l10n.pedigreePackagesExhaustedWarning),
          ] else if (isLow) ...[
            SizedBox(height: 10),
            _WarningChip(text: l10n.pedigreePackagesLowQuotaWarning),
          ],
        ],
      ),
    );
  }
}

class _WarningChip extends StatelessWidget {
  final String text;

  const _WarningChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.orange, size: 15),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.orange,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProofPickerSheet extends StatefulWidget {
  final void Function(PlatformFile? file) onConfirm;

  const _ProofPickerSheet({required this.onConfirm});

  @override
  State<_ProofPickerSheet> createState() => _ProofPickerSheetState();
}

class _ProofPickerSheetState extends State<_ProofPickerSheet> {
  PlatformFile? _file;

  Future<void> _pick() async {
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (file != null) setState(() => _file = file);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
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
          SizedBox(height: 20),
          Text(
            AppLocalizations.of(context).paymentProofTitle,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 6),
          Text(
            AppLocalizations.of(context).migratedText182,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: _pick,
            icon: Icon(Icons.attach_file_rounded, size: 18),
            label: Text(
              _file == null ? AppLocalizations.of(context).akhtrMlf : _file!.name,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              minimumSize: Size(double.infinity, 46),
            ),
          ),
          if (_file != null) ...[
            SizedBox(height: 6),
            Text(
              '${(_file!.size / 1024).toStringAsFixed(1)} KB',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
          SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => widget.onConfirm(_file),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                AppLocalizations.of(context).orderConfirmationTitle,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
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
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.textHint),
            SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: 18),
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
