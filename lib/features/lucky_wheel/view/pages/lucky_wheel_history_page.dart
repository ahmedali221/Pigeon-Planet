import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/di/injection.dart';
import '../../../promotions/model/user_promotion_grant_model.dart';
import '../../../promotions/view/pages/promotions_offers_page.dart';
import '../../model/lucky_wheel_spin_history_model.dart';
import '../../viewmodel/lucky_wheel_history_cubit.dart';

import '../../../../l10n/app_localizations.dart';
class LuckyWheelHistoryPage extends StatelessWidget {
  const LuckyWheelHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LuckyWheelHistoryCubit>()..load(),
      child: _HistoryView(),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: AppLocalizations.of(context).sjlAjlaAlhz,
        actions: [
          BlocBuilder<LuckyWheelHistoryCubit, LuckyWheelHistoryState>(
            buildWhen: (prev, curr) => prev.status != curr.status,
            builder: (context, state) => IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              onPressed: state.status == LuckyWheelHistoryStatus.loading
                  ? null
                  : () => context.read<LuckyWheelHistoryCubit>().load(),
            ),
          ),
        ],
      ),
      body: BlocBuilder<LuckyWheelHistoryCubit, LuckyWheelHistoryState>(
        builder: (context, state) {
          if (state.status == LuckyWheelHistoryStatus.initial ||
              state.status == LuckyWheelHistoryStatus.loading) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (state.status == LuckyWheelHistoryStatus.error) {
            return _ErrorState(
              message: state.errorMessage ?? AppLocalizations.of(context).errorOccurred,
              onRetry: () => context.read<LuckyWheelHistoryCubit>().load(),
            );
          }
          if (state.spins.isEmpty) {
            return _EmptyState();
          }
          final isLoadingMore =
              state.status == LuckyWheelHistoryStatus.loadingMore;
          return ListView.builder(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: state.spins.length + (state.hasMore ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == state.spins.length) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: isLoadingMore
                        ? CircularProgressIndicator(color: AppColors.primary)
                        : TextButton(
                            onPressed: () =>
                                context.read<LuckyWheelHistoryCubit>().loadMore(),
                            child: Text(
                              AppLocalizations.of(context).loadMore,
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ),
                  ),
                );
              }
              return _SpinTile(spin: state.spins[i]);
            },
          );
        },
      ),
    );
  }
}

class _SpinTile extends StatelessWidget {
  final LuckyWheelSpinHistoryModel spin;

  const _SpinTile({required this.spin});

  String? _usageHint(AppLocalizations l) => switch (spin.prizeType) {
        'pp_coins' => l.prizeUsagePpCoins,
        'discount_offer' => l.prizeUsageDiscountOffer,
        'cashback_offer' => l.prizeUsageCashbackOffer,
        'badge' => l.prizeUsageBadge,
        'free_pedigree_upload' => l.prizeUsageFreePedigreeUpload,
        'free_pedigree_scan' => l.prizeUsageFreePedigreeScan,
        'free_auction' => l.prizeUsageFreeAuction,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final awarded = spin.wasAwarded;
    final color = awarded ? AppColors.success : AppColors.textSecondary;

    final d = spin.createdAt;
    final dateStr =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final timeStr =
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

    final usageHint = awarded ? _usageHint(l) : null;
    final grant = spin.promotionGrant;
    final pedigreeStatus = spin.pedigreeCreditStatus;
    final auctionCreditStatus = spin.auctionCreditStatus;
    final hasRewardInfo = usageHint != null ||
        grant != null ||
        pedigreeStatus != null ||
        auctionCreditStatus != null;

    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(spin.emoji, style: TextStyle(fontSize: 22)),
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spin.prizeLabel,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '$dateStr  $timeStr',
                      style: TextStyle(fontSize: 11, color: AppColors.textHint),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  awarded ? l.tmAlfwz : l.lmTfz,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (awarded && spin.prizeDescription.isNotEmpty) ...[
            SizedBox(height: 8),
            Padding(
              padding: EdgeInsetsDirectional.only(start: 62),
              child: Text(
                spin.prizeDescription,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          ],
          if (hasRewardInfo) ...[
            SizedBox(height: 10),
            _RewardInfoBox(
              hint: usageHint,
              grant: grant,
              pedigreeStatus: pedigreeStatus,
              auctionCreditStatus: auctionCreditStatus,
              color: color,
            ),
          ],
        ],
      ),
    );
  }
}

/// Tells the user what their prize actually is and how to use it — shown
/// under each awarded spin so a win isn't just a label in a log.
class _RewardInfoBox extends StatelessWidget {
  final String? hint;
  final UserPromotionGrantModel? grant;
  final String? pedigreeStatus;
  final String? auctionCreditStatus;
  final Color color;

  const _RewardInfoBox({
    required this.hint,
    required this.grant,
    required this.pedigreeStatus,
    required this.auctionCreditStatus,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hint != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 14, color: color),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hint!,
                    style: TextStyle(fontSize: 12, color: color, height: 1.4),
                  ),
                ),
              ],
            ),
          if (grant != null) ...[
            if (hint != null) SizedBox(height: 8),
            _RedeemStatusRow(
              statusLabel: _promotionStatusLabel(grant!.status),
              statusColor: _promotionStatusColor(grant!.status),
              expiresAt: grant!.expiresAt,
              onView: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PromotionsOffersPage()),
              ),
            ),
          ],
          if (pedigreeStatus != null) ...[
            if (hint != null) SizedBox(height: 8),
            _RedeemStatusRow(
              statusLabel: _creditStatusLabel(pedigreeStatus!),
              statusColor: _creditStatusColor(pedigreeStatus!),
              expiresAt: null,
              onView: null,
            ),
          ],
          if (auctionCreditStatus != null) ...[
            if (hint != null) SizedBox(height: 8),
            _RedeemStatusRow(
              statusLabel: _creditStatusLabel(auctionCreditStatus!),
              statusColor: _creditStatusColor(auctionCreditStatus!),
              expiresAt: null,
              onView: null,
            ),
          ],
        ],
      ),
    );
  }

  String _promotionStatusLabel(String status) => switch (status) {
        'active' => localizedText(ar: 'صالح للاستخدام', en: 'Ready to use'),
        'redeemed' => localizedText(ar: 'تم الاستخدام', en: 'Redeemed'),
        'expired' => localizedText(ar: 'منتهي الصلاحية', en: 'Expired'),
        'cancelled' => localizedText(ar: 'ملغي', en: 'Cancelled'),
        _ => status,
      };

  Color _promotionStatusColor(String status) => switch (status) {
        'active' => AppColors.success,
        'redeemed' => AppColors.textSecondary,
        'expired' => AppColors.error,
        'cancelled' => AppColors.textSecondary,
        _ => AppColors.textSecondary,
      };

  String _creditStatusLabel(String status) => switch (status) {
        'active' => localizedText(ar: 'جاهز للاستخدام', en: 'Ready to use'),
        'redeemed' => localizedText(ar: 'تم الاستخدام', en: 'Used'),
        'cancelled' => localizedText(ar: 'ملغي', en: 'Cancelled'),
        _ => status,
      };

  Color _creditStatusColor(String status) => switch (status) {
        'active' => AppColors.success,
        'redeemed' => AppColors.textSecondary,
        'cancelled' => AppColors.textSecondary,
        _ => AppColors.textSecondary,
      };
}

class _RedeemStatusRow extends StatelessWidget {
  final String statusLabel;
  final Color statusColor;
  final String? expiresAt;
  final VoidCallback? onView;

  const _RedeemStatusRow({
    required this.statusLabel,
    required this.statusColor,
    required this.expiresAt,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final expiry = expiresAt != null ? DateTime.tryParse(expiresAt!) : null;
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            statusLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: statusColor,
            ),
          ),
        ),
        if (expiry != null) ...[
          SizedBox(width: 8),
          Expanded(
            child: Text(
              localizedText(
                ar:
                    'ينتهي: ${expiry.year}-${expiry.month.toString().padLeft(2, '0')}-${expiry.day.toString().padLeft(2, '0')}',
                en:
                    'Ends: ${expiry.year}-${expiry.month.toString().padLeft(2, '0')}-${expiry.day.toString().padLeft(2, '0')}',
              ),
              style: TextStyle(fontSize: 11, color: AppColors.textHint),
            ),
          ),
        ] else
          Spacer(),
        if (onView != null)
          GestureDetector(
            onTap: onView,
            child: Text(
              localizedText(ar: 'عرض', en: 'View'),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_rounded,
              color: AppColors.primary,
              size: 36,
            ),
          ),
          SizedBox(height: 16),
          Text(
            l.migratedText116,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            l.migratedText117,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: AppColors.error, size: 48),
            SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ),
      ),
    );
  }
}
