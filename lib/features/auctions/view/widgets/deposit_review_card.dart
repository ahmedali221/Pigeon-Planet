import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/price_text.dart';
import '../../model/auction_item_model.dart';
import '../../viewmodel/auction_wins_bloc.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// بطاقة مراجعة العربون — تظهر لصاحب المزاد عندما يرسل الفائز إثبات
/// دفع العربون: تعرض الصورة والمدة والمبلغ مع زرّي الموافقة والرفض.
class DepositReviewCard extends StatelessWidget {
  final AuctionItemModel item;
  final VoidCallback onChanged;

  const DepositReviewCard({
    super.key,
    required this.item,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final proof = item.depositProof;
    if (proof == null) return const SizedBox.shrink();

    return BlocProvider<AuctionWinsBloc>(
      create: (_) => sl<AuctionWinsBloc>(),
      child: BlocListener<AuctionWinsBloc, AuctionWinsState>(
        listenWhen: (p, c) => p.isReviewing && !c.isReviewing,
        listener: (context, state) {
          if (state.reviewError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.reviewError!),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state.reviewCompleted) {
            onChanged();
          }
        },
        child: _DepositReviewBody(item: item),
      ),
    );
  }
}

class _DepositReviewBody extends StatelessWidget {
  final AuctionItemModel item;
  const _DepositReviewBody({required this.item});

  void _confirmReject(BuildContext context, int proofId) {
    String reason = '';
    final bloc = context.read<AuctionWinsBloc>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).migratedText062),
        content: TextField(
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).sbbAlrfdAkhtyary2,
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => reason = v,
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              bloc.add(DepositRejectRequested(
                proofId: proofId,
                itemId: item.id,
                reason: reason.trim().isEmpty ? null : reason.trim(),
              ));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(AppLocalizations.of(context).reject, style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final proof = item.depositProof!;
    final (statusLabel, statusColor) = switch (proof.status) {
      'pending' => (AppLocalizations.of(context).bantzarMrajatk, AppColors.orange),
      'approved' => (AppLocalizations.of(context).matmdAltyrMhjwzLlfayz, AppColors.success),
      _ => (AppLocalizations.of(context).mrfwd2, AppColors.error),
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
      ),
      child: BlocBuilder<AuctionWinsBloc, AuctionWinsState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.receipt_long_rounded,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.migratedText063,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: statusColor.withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AppLocalizations.of(context).depositReviewSummary(
                  item.winnerUsername ?? '—',
                  proof.tierDays ?? '-',
                  context.dualPriceString(proof.amount ?? 0, item.currency, isOwner: true),
                ),
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
              if (proof.proofUrl.isNotEmpty) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    proof.proofUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: 80,
                      color: AppColors.pageBackground,
                      alignment: Alignment.center,
                      child: Text(
                        l.migratedText050,
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ),
              ],
              if (proof.isPending) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: state.isReviewing
                            ? null
                            : () => context.read<AuctionWinsBloc>().add(
                                  DepositApproveRequested(
                                    proofId: proof.id,
                                    itemId: item.id,
                                  ),
                                ),
                        icon: state.isReviewing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_rounded,
                                color: Colors.white, size: 18),
                        label: Text(
                          l.migratedText064,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: state.isReviewing
                            ? null
                            : () => _confirmReject(context, proof.id),
                        icon: const Icon(Icons.close_rounded,
                            color: AppColors.error, size: 18),
                        label: Text(
                          l.reject,
                          style: TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.error),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
