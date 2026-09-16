import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/datasources/points_remote_datasource.dart';

String _prizeEmoji(String prizeType) => switch (prizeType) {
  'badge' => '🏅',
  'discount' => '🏷️',
  'free_pedigree_scan' => '📷',
  'free_pedigree_upload' => '📜',
  _ => '🎁',
};

String? _usageHint(AppLocalizations l, String prizeType) => switch (prizeType) {
  'badge' => l.pointsPrizeUsageBadge,
  'discount' => l.pointsPrizeUsageDiscount,
  'free_pedigree_scan' => l.pointsPrizeUsageFreeScan,
  'free_pedigree_upload' => l.pointsPrizeUsageFreeUpload,
  _ => null,
};

/// PP Coins prize catalog — a customer or seller spends points on a badge,
/// discount voucher, or free pedigree scan/upload credit that a manager
/// configured. Deliberately a separate flow from the Lucky Wheel; nothing
/// here shares code or data with it.
class PointsPrizeCatalogSection extends StatefulWidget {
  final int pointsBalance;
  final ValueChanged<int>? onBalanceChanged;

  const PointsPrizeCatalogSection({
    super.key,
    required this.pointsBalance,
    this.onBalanceChanged,
  });

  @override
  State<PointsPrizeCatalogSection> createState() =>
      _PointsPrizeCatalogSectionState();
}

class _PointsPrizeCatalogSectionState
    extends State<PointsPrizeCatalogSection> {
  late Future<List<PointsPrizeModel>> _future;
  int? _redeemingId;

  @override
  void initState() {
    super.initState();
    _future = sl<PointsRemoteDataSource>().fetchRedeemablePrizes();
  }

  Future<void> _redeem(PointsPrizeModel prize) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmPurchaseTitle),
        content: Text(l10n.pointsPrizeConfirmMessage(prize.pointCost)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(l10n.confirm, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _redeemingId = prize.id);
    try {
      final datasource = sl<PointsRemoteDataSource>();
      final key = 'points-prize-${prize.id}-${DateTime.now().microsecondsSinceEpoch}';
      final result = await datasource.redeemPrize(
        prize.id,
        idempotencyKey: key,
      );
      if (!mounted) return;
      widget.onBalanceChanged?.call(result.pointBalance);
      setState(() {
        _future = sl<PointsRemoteDataSource>().fetchRedeemablePrizes();
      });
      await _showSuccessDialog(prize, result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tryAgainError),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _redeemingId = null);
    }
  }

  Future<void> _showSuccessDialog(
    PointsPrizeModel prize,
    PointsPrizeRedeemResult result,
  ) {
    final l10n = AppLocalizations.of(context);
    final hint = _usageHint(l10n, prize.prizeType);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.pointsPrizeSuccessTitle)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(prize.label, style: const TextStyle(fontWeight: FontWeight.bold)),
            if (hint != null) ...[
              const SizedBox(height: 6),
              Text(
                hint,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              l10n.pointsPrizeNewBalance(result.pointBalance),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(l10n.close, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<PointsPrizeModel>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ),
          );
        }
        final prizes = snapshot.data ?? const <PointsPrizeModel>[];
        if (prizes.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(Icons.redeem_rounded, color: AppColors.textSecondary, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.pointsPrizeSectionEmpty,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        }
        return Column(
          children: prizes
              .map(
                (prize) => _PrizeCard(
                  prize: prize,
                  isRedeeming: _redeemingId == prize.id,
                  canAfford: widget.pointsBalance >= prize.pointCost,
                  onTap: () => _redeem(prize),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _PrizeCard extends StatelessWidget {
  final PointsPrizeModel prize;
  final bool isRedeeming;
  final bool canAfford;
  final VoidCallback onTap;

  const _PrizeCard({
    required this.prize,
    required this.isRedeeming,
    required this.canAfford,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hint = _usageHint(l10n, prize.prizeType);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(_prizeEmoji(prize.prizeType), style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          prize.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (prize.quantityTotal != null && prize.remaining != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n.pointsPrizeRemainingLeft(prize.remaining!),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.orange,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (prize.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      prize.description,
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (hint != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      hint,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.monetization_on_rounded, color: AppColors.orange, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        l10n.pointsAmount(prize.pointCost),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.orange,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: (isRedeeming || !canAfford) ? null : onTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: canAfford
                                ? LinearGradient(
                                    colors: [AppColors.primaryDark, AppColors.primary],
                                    begin: Alignment.centerRight,
                                    end: Alignment.centerLeft,
                                  )
                                : null,
                            color: canAfford ? null : AppColors.inputBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: isRedeeming
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  l10n.redeem,
                                  style: TextStyle(
                                    color: canAfford ? Colors.white : AppColors.textHint,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
