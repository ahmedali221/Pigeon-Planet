import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/auction_labels.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../model/auction_entry_deposit_model.dart';
import '../../model/auction_model.dart';
import '../../viewmodel/auction_entry_deposit_bloc.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// طلبات عربون الدخول — قائمة كل الطلبات على مزاد واحد يراجعها البائع
/// (خلافاً لعربون ما بعد الفوز، هنا قد يقدّم عدة عملاء طلباً في وقت واحد).
class EntryDepositRequestsPage extends StatelessWidget {
  final AuctionModel auction;
  const EntryDepositRequestsPage({super.key, required this.auction});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuctionEntryDepositBloc>(
      create: (_) => sl<AuctionEntryDepositBloc>()
        ..add(EntryDepositListRequested(auction.id)),
      child: _EntryDepositRequestsView(auction: auction),
    );
  }
}

class _EntryDepositRequestsView extends StatelessWidget {
  final AuctionModel auction;
  const _EntryDepositRequestsView({required this.auction});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(title: AppLocalizations.of(context).tlbatArbwnAldkhwl2),
      body: BlocListener<AuctionEntryDepositBloc, AuctionEntryDepositState>(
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
          }
        },
        child: BlocBuilder<AuctionEntryDepositBloc, AuctionEntryDepositState>(
          builder: (context, state) {
            if (state.isListLoading && state.deposits.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            if (state.listError != null && state.deposits.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: AppColors.error),
                      const SizedBox(height: 12),
                      Text(
                        state.listError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context
                            .read<AuctionEntryDepositBloc>()
                            .add(EntryDepositListRequested(auction.id)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(l.retry),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (state.deposits.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_outlined,
                        size: 64, color: AppColors.textHint),
                    SizedBox(height: 12),
                    Text(
                      l.migratedText047,
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 15),
                    ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async => context
                  .read<AuctionEntryDepositBloc>()
                  .add(EntryDepositListRequested(auction.id)),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.deposits.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _EntryDepositRequestCard(
                  deposit: state.deposits[i],
                  auctionId: auction.id,
                  currency: auction.currency,
                  isReviewing: state.isReviewing,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EntryDepositRequestCard extends StatelessWidget {
  final AuctionEntryDepositModel deposit;
  final int auctionId;
  final String currency;
  final bool isReviewing;

  const _EntryDepositRequestCard({
    required this.deposit,
    required this.auctionId,
    required this.currency,
    required this.isReviewing,
  });

  void _confirmReject(BuildContext context) {
    String reason = '';
    final bloc = context.read<AuctionEntryDepositBloc>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).migratedText048),
        content: TextField(
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).sbbAlrfdAkhtyary,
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
              bloc.add(EntryDepositRejectRequested(
                id: deposit.id,
                auctionId: auctionId,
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
    final (statusLabel, statusColor) = switch (deposit.status) {
      'pending' => (AppLocalizations.of(context).bantzarAlmrajaa, AppColors.orange),
      'approved' => (AppLocalizations.of(context).matmd, AppColors.success),
      _ => (AppLocalizations.of(context).mrfwd, AppColors.error),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline_rounded,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  deposit.bidderUsername.isNotEmpty
                      ? deposit.bidderUsername
                      : AppLocalizations.of(context).amyl,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: statusColor.withValues(alpha: 0.35)),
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
            localizedText(ar: 'المبلغ: ${context.dualPriceString(deposit.amount, currency)}  •  ${paymentMethodLabel(deposit.paymentMethod, AppLocalizations.of(context))}', en: 'Amount: ${context.dualPriceString(deposit.amount, currency)} • ${paymentMethodLabel(deposit.paymentMethod, AppLocalizations.of(context))}'),
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          if (deposit.isRejected && deposit.rejectionReason.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              localizedText(ar: 'سبب الرفض: ${deposit.rejectionReason}', en: 'Reason for rejection: ${deposit.rejectionReason}'),
              style: const TextStyle(fontSize: 12, color: AppColors.error),
            ),
          ],
          if (deposit.isApproved && deposit.isRefunded) ...[
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context).migratedText049,
              style: TextStyle(fontSize: 12, color: AppColors.success),
            ),
          ],
          if (deposit.proofUrl.isNotEmpty) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                deposit.proofUrl,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  height: 80,
                  color: AppColors.pageBackground,
                  alignment: Alignment.center,
                  child: Text(
                    AppLocalizations.of(context).migratedText050,
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ),
            ),
          ],
          if (deposit.isPending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isReviewing
                        ? null
                        : () => context.read<AuctionEntryDepositBloc>().add(
                              EntryDepositApproveRequested(
                                id: deposit.id,
                                auctionId: auctionId,
                              ),
                            ),
                    icon: const Icon(Icons.check_rounded,
                        color: Colors.white, size: 18),
                    label: Text(
                      AppLocalizations.of(context).accept,
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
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
                    onPressed:
                        isReviewing ? null : () => _confirmReject(context),
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.error, size: 18),
                    label: Text(
                      AppLocalizations.of(context).reject,
                      style: TextStyle(
                          color: AppColors.error, fontWeight: FontWeight.bold),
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
          if (deposit.isApproved && !deposit.isRefunded) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isReviewing
                    ? null
                    : () => context.read<AuctionEntryDepositBloc>().add(
                          EntryDepositMarkRefundedRequested(
                            id: deposit.id,
                            auctionId: auctionId,
                          ),
                        ),
                icon: const Icon(Icons.replay_rounded,
                    color: AppColors.purple, size: 18),
                label: Text(
                  AppLocalizations.of(context).migratedText051,
                  style: TextStyle(
                      color: AppColors.purple, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.purple),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
