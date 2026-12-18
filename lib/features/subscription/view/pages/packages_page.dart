import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../model/subscription_package_model.dart';
import '../../viewmodel/packages_bloc.dart';
import '../../viewmodel/packages_event.dart';
import '../../viewmodel/packages_state.dart';
import '../../../promotions/model/user_promotion_grant_model.dart';
import '../../../promotions/view/widgets/promotion_grant_picker.dart';
import '../../../point_purchases/view/widgets/platform_payment_method_picker.dart';
import '../widgets/package_card.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
class PackagesPage extends StatelessWidget {
  final bool pointsOnly;

  const PackagesPage({super.key, this.pointsOnly = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PackagesBloc(datasource: sl())
        ..add(PackagesLoadRequested()),
      child: _PackagesView(pointsOnly: pointsOnly),
    );
  }
}

class _PackagesView extends StatefulWidget {
  final bool pointsOnly;

  const _PackagesView({required this.pointsOnly});

  @override
  State<_PackagesView> createState() => _PackagesViewState();
}

class _PackagesViewState extends State<_PackagesView> {
  int _selectedIndex = 0;

  ({IconData icon, Color color, Color light, String? badge}) _style(
    PackageModel p,
  ) {
    if (p.points <= 75) {
      return (
        icon: Icons.bolt_rounded,
        color: AppColors.blue,
        light: AppColors.blueLight,
        badge: null,
      );
    }
    if (p.points <= 200) {
      return (
        icon: Icons.workspace_premium_rounded,
        color: AppColors.primary,
        light: AppColors.primaryLight,
        badge: AppLocalizations.of(context).alakthrShabya,
      );
    }
    if (p.points <= 600) {
      return (
        icon: Icons.star_rounded,
        color: AppColors.orange,
        light: AppColors.orangeLight,
        badge: null,
      );
    }
    return (
      icon: Icons.emoji_events_rounded,
      color: AppColors.purple,
      light: AppColors.purpleLight,
      badge: null,
    );
  }

  String _periodStr(int days) {
    if (days == 30) return AppLocalizations.of(context).shhr2;
    if (days == 60) return AppLocalizations.of(context).shhran;
    if (days % 30 == 0) return AppLocalizations.of(context).ashhr(days ~/ 30);
    return AppLocalizations.of(context).ywm3(days);
  }

  List<String> _features(PackageModel p) {
    final lines = <String>[];
    if (p.localizedDescription.isNotEmpty) {
      for (final line in p.localizedDescription.split(RegExp(r'[\r\n]+'))) {
        final t = line.trim();
        if (t.isNotEmpty) lines.add(t);
      }
    }
    lines.add(AppLocalizations.of(context).nqtaIjmalya(p.points));
    lines.add(AppLocalizations.of(context).auction11(p.auctionCost));
    lines.add(AppLocalizations.of(context).nshrMntjNqtaLklMntj(p.productCost));
    lines.add(AppLocalizations.of(context).salhaLmda(_periodStr(p.activationPeriodDays)));
    if (p.isRedeemableWithPoints) {
      lines.add(AppLocalizations.of(context).redeemDiscountVoucherCta(p.pointCost!));
    }
    return lines;
  }

  Future<void> _handleSubscribe(
    BuildContext context,
    PackagesBloc bloc,
    PackageModel package,
  ) async {
    if (!package.isRedeemableWithPoints) {
      await _showProofSheet(context, bloc, package);
      return;
    }

    final usePoints = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context).redeemPackageWithPointsBannerTitle),
        content: Text(
          AppLocalizations.of(context).confirmRedeemOfferMessage(package.pointCost!),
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
              AppLocalizations.of(context).redeemDiscountVoucherCta(package.pointCost!),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (!context.mounted || usePoints == null) return;

    if (usePoints) {
      bloc.add(PackageRequestSubmitted(package.id, usePoints: true));
    } else {
      await _showProofSheet(context, bloc, package);
    }
  }

  Future<void> _showProofSheet(
    BuildContext context,
    PackagesBloc bloc,
    PackageModel package,
  ) async {
    PlatformFile? pickedFile;
    int? pickedGrantId;
    String? pickedMethod;
    var confirmed = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ProofPickerSheet(
        package: package,
        onConfirm: (file, grantId, method) {
          pickedFile = file;
          pickedGrantId = grantId;
          pickedMethod = method;
          confirmed = true;
          Navigator.of(context).pop();
        },
      ),
    );
    // Swiping the sheet away is a cancel, not a proof-less submit.
    if (!confirmed || !context.mounted) return;
    bloc.add(
      PackageRequestSubmitted(
        package.id,
        proofFile: pickedFile,
        promotionGrantId: pickedGrantId,
        paymentMethod: pickedMethod,
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(fontSize: 14)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PackagesBloc, PackagesState>(
      listenWhen: (prev, curr) =>
          (curr.requestSuccess && !prev.requestSuccess) ||
          (curr.requestError != null &&
              curr.requestError != prev.requestError) ||
          (curr.cancelError != null &&
              curr.cancelError != prev.cancelError),
      listener: (context, state) {
        if (state.requestSuccess) {
          _showSnackBar(
            context,
            AppLocalizations.of(context).no29,
            AppColors.success,
          );
        } else if (state.requestError != null) {
          _showSnackBar(context, state.requestError!, AppColors.error);
        } else if (state.cancelError != null) {
          _showSnackBar(context, state.cancelError!, AppColors.error);
        }
      },
      builder: (context, state) {
        final bloc = context.read<PackagesBloc>();
        final isRequesting = state.status == PackagesStatus.requesting;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0.5,
            titleWidget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.pointsOnly
                      ? AppLocalizations.of(context).redeemPackageWithPointsBannerTitle
                      : AppLocalizations.of(context).migratedText222,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.pointsOnly
                      ? AppLocalizations.of(context).redeemPackageWithPointsBannerSubtitle
                      : AppLocalizations.of(context).migratedText223,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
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
                onPressed: state.status == PackagesStatus.loading
                    ? null
                    : () => bloc.add(PackagesLoadRequested()),
              ),
            ],
          ),
          body: switch (state.status) {
            PackagesStatus.loading || PackagesStatus.initial =>
              Center(child: CircularProgressIndicator()),
            PackagesStatus.error => _ErrorView(
                message: state.errorMessage ?? AppLocalizations.of(context).errorOccurred8,
                onRetry: () => bloc.add(PackagesLoadRequested()),
              ),
            _ => _buildLoaded(context, state, bloc, isRequesting),
          },
        );
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    PackagesState state,
    PackagesBloc bloc,
    bool isRequesting,
  ) {
    final packages = widget.pointsOnly
        ? state.packages.where((p) => p.isRedeemableWithPoints).toList()
        : state.packages;

    if (packages.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context).migratedText224,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        // Package scope clarification (points vs pedigree vs loft manager)
        _PackageScopeInfoCard(),
        SizedBox(height: 16),

        // Active package banners (one per active package — multiple now allowed)
        if (state.activePackages.isNotEmpty) ...[
          for (final active in state.activePackages) ...[
            _ActivePackageBanner(active: active, periodStr: _periodStr),
            SizedBox(height: 12),
          ],
          SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).migratedText225,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 12),
        ],

        // Pending package card
        if (state.pendingPackage != null) ...[
          _PendingPackageBanner(
            pending: state.pendingPackage!,
            cancelling: state.cancelling,
            onCancel: () => bloc.add(
              PackageCancelRequested(state.pendingPackage!.id),
            ),
          ),
          SizedBox(height: 16),
        ],

        // Package cards
        ...packages.asMap().entries.map((entry) {
          final i = entry.key;
          final pkg = entry.value;
          final s = _style(pkg);
          return Padding(
            padding: EdgeInsets.only(
              bottom: i < packages.length - 1 ? 14 : 0,
            ),
            child: PlanCard(
              index: i,
              selectedIndex: _selectedIndex,
              onTap: () => setState(() => _selectedIndex = i),
              name: pkg.localizedName,
              priceEgp: double.tryParse(pkg.price) ?? 0,
              period: _periodStr(pkg.activationPeriodDays),
              color: s.color,
              lightColor: s.light,
              icon: s.icon,
              badge: s.badge,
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

// ── Package scope info card ───────────────────────────────────────────────────

class _PackageScopeInfoCard extends StatelessWidget {
  const _PackageScopeInfoCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.packageScopeTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _ScopeRow(
            included: true,
            title: l.sellerAccountScopeLabel,
            subtitle: l.sellerAccountScopeDesc,
          ),
          SizedBox(height: 8),
          _ScopeRow(
            included: false,
            title: 'Loft Manager',
            subtitle: l.loftManagerScopeDesc,
          ),
          SizedBox(height: 12),
          Divider(color: AppColors.primary.withValues(alpha: 0.15), height: 1),
          SizedBox(height: 12),
          Text(
            l.packagesIndependenceNote,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _ScopeRow extends StatelessWidget {
  final bool included;
  final String title;
  final String subtitle;

  const _ScopeRow({
    required this.included,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          included ? Icons.check_circle_rounded : Icons.cancel_rounded,
          color: included ? AppColors.success : AppColors.textHint,
          size: 18,
        ),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: included
                          ? AppColors.success.withValues(alpha: 0.12)
                          : AppColors.textHint.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      included
                          ? AppLocalizations.of(context).scopeIncludedBadge
                          : AppLocalizations.of(context).scopeSeparatePackageBadge,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: included ? AppColors.success : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Pending package banner ────────────────────────────────────────────────────

class _PendingPackageBanner extends StatelessWidget {
  final PendingSellerPackageModel pending;
  final bool cancelling;
  final VoidCallback onCancel;

  const _PendingPackageBanner({
    required this.pending,
    required this.cancelling,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final hasProof = pending.paymentProofUrl != null &&
        pending.paymentProofUrl!.isNotEmpty;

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
              SizedBox(width: 8),
              cancelling
                  ? SizedBox(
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
                        padding: EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                              color: AppColors.error.withValues(alpha: 0.4)),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context).cancel,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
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
          if (!pending.paidWithPoints && pending.price > 0) ...[
            SizedBox(height: 10),
            _PendingPriceRow(
              label: localizedText(
                ar: pending.hasDiscount ? 'السعر الأصلي' : 'المبلغ المطلوب',
                en: pending.hasDiscount ? 'Original price' : 'Amount due',
              ),
              amount: pending.price,
              struck: pending.hasDiscount,
            ),
            if (pending.hasDiscount) ...[
              SizedBox(height: 4),
              _PendingPriceRow(
                label: localizedText(
                  ar: 'المبلغ بعد الخصم',
                  en: 'Amount after discount',
                ),
                amount: pending.priceAfterDiscount,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _PendingPriceRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool struck;

  const _PendingPriceRow({
    required this.label,
    required this.amount,
    this.struck = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: struck ? FontWeight.normal : FontWeight.w600,
            color: struck ? AppColors.textSecondary : AppColors.textPrimary,
          ),
        ),
        PriceText(
          amount,
          style: TextStyle(
            fontSize: struck ? 12 : 15,
            fontWeight: FontWeight.bold,
            color: struck ? AppColors.textSecondary : AppColors.success,
            decoration: struck ? TextDecoration.lineThrough : null,
          ),
        ),
      ],
    );
  }
}

// ── Active package banner ─────────────────────────────────────────────────────

class _ActivePackageBanner extends StatelessWidget {
  final ActiveSellerPackageModel active;
  final String Function(int) periodStr;

  const _ActivePackageBanner({
    required this.active,
    required this.periodStr,
  });

  String _formatDate(DateTime dt, AppLocalizations l10n) {
    final months = [
      l10n.ynayr, l10n.fbrayr, l10n.mars, l10n.abryl, l10n.mayw, l10n.ywnyw,
      l10n.ywlyw, l10n.aghsts, l10n.sbtmbr, l10n.aktwbr, l10n.nwfmbr, l10n.dysmbr,
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = active.package.points;
    final remaining = active.remainingPoints;
    final progress = total > 0 ? (remaining / total).clamp(0.0, 1.0) : 0.0;
    // "Almost out" means the balance can't cover another publish — not a
    // percentage of the package, which flagged a large balance as low.
    final cheapestAction = [active.auctionCost, active.productCost]
        .where((c) => c > 0)
        .fold<int?>(null, (m, c) => m == null || c < m ? c : m);
    final isLow = total > 0 &&
        (cheapestAction != null
            ? remaining < cheapestAction
            : progress < 0.1);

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
          // Title
          Row(
            children: [
              Icon(Icons.verified_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  localizedText(
                    ar: 'باقتك الحالية: ${active.package.localizedName}',
                    en: 'Your current package: ${active.package.localizedName}',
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

          // Points progress label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).migratedText227,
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
          SizedBox(height: 12),

          // Cost chips + expiry
          Row(
            children: [
              _Chip(
                icon: Icons.gavel_rounded,
                label: l10n.auction12(active.auctionCost),
              ),
              SizedBox(width: 8),
              _Chip(
                icon: Icons.inventory_2_rounded,
                label: l10n.mntjNqta(active.productCost),
              ),
              Spacer(),
              if (active.expiresAt != null)
                Text(
                  localizedText(ar: 'تنتهي ${_formatDate(active.expiresAt!, l10n)}', en: 'Ending ${_formatDate(active.expiresAt!, l10n)}'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 11,
                  ),
                ),
            ],
          ),

          // Low-points warning
          if (isLow) ...[
            SizedBox(height: 10),
            Container(
              padding:
                  EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.orange.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.orange.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: AppColors.orange, size: 15),
                  SizedBox(width: 6),
                  Text(
                    AppLocalizations.of(context).migratedText228,
                    style: TextStyle(
                      color: AppColors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 13),
          SizedBox(width: 4),
          Text(label,
              style: TextStyle(color: Colors.white, fontSize: 11)),
        ],
      ),
    );
  }
}

// ── Proof picker bottom sheet ─────────────────────────────────────────────────

class _ProofPickerSheet extends StatefulWidget {
  final PackageModel package;
  final void Function(
    PlatformFile? file,
    int? promotionGrantId,
    String? paymentMethod,
  ) onConfirm;

  const _ProofPickerSheet({required this.package, required this.onConfirm});

  @override
  State<_ProofPickerSheet> createState() => _ProofPickerSheetState();
}

class _ProofPickerSheetState extends State<_ProofPickerSheet> {
  PlatformFile? _file;
  int? _selectedGrantId;
  UserPromotionGrantModel? _selectedGrant;
  String? _paymentMethod;
  bool _paymentMethodsAvailable = false;

  bool get _canConfirm =>
      _file != null && (!_paymentMethodsAvailable || _paymentMethod != null);

  Future<void> _pick() async {
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (file != null && mounted) setState(() => _file = file);
  }

  @override
  Widget build(BuildContext context) {
    final grossAmount = double.tryParse(widget.package.price) ?? 0;
    final discountedAmount = _selectedGrant?.finalAmountAfter(grossAmount);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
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
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.pageBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localizedText(
                        ar: discountedAmount != null ? 'السعر الأصلي' : 'المبلغ المطلوب',
                        en: discountedAmount != null ? 'Original price' : 'Amount due',
                      ),
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    PriceText(
                      grossAmount,
                      style: TextStyle(
                        fontSize: discountedAmount != null ? 13 : 17,
                        fontWeight: FontWeight.bold,
                        color: discountedAmount != null ? AppColors.textSecondary : AppColors.primary,
                        decoration: discountedAmount != null ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ],
                ),
                if (discountedAmount != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localizedText(ar: 'المبلغ بعد الخصم', en: 'Amount after discount'),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      PriceText(
                        discountedAmount,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.success),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 16),
          PlatformPaymentMethodPicker(
            selected: _paymentMethod,
            onSelected: (v) => setState(() => _paymentMethod = v),
            onAvailabilityResolved: (available) {
              if (mounted) setState(() => _paymentMethodsAvailable = available);
            },
          ),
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
          PromotionGrantPicker(
            selectedGrantId: _selectedGrantId,
            onSelected: (id) => setState(() => _selectedGrantId = id),
            onGrantResolved: (grant) => setState(() => _selectedGrant = grant),
            // `Package` carries no currency of its own — only
            // currency-unscoped grants (offer.currency == null) apply.
            isEligible: (grant) =>
                grant.discountCurrency == null &&
                (grant.discountMinimumOrderPrice == null ||
                    grossAmount >= grant.discountMinimumOrderPrice!),
          ),
          SizedBox(height: 8),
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
              onPressed: _canConfirm
                  ? () => widget.onConfirm(
                        _file,
                        _selectedGrantId,
                        _paymentMethod,
                      )
                  : null,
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
      ),
    );
  }
}

// ── Error view ────────────────────────────────────────────────────────────────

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
            Icon(Icons.cloud_off_rounded,
                size: 56, color: AppColors.textHint),
            SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 14),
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
