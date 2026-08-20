import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../../core/di/injection.dart';
import '../../model/cashback_transaction_model.dart';
import '../../viewmodel/promotions_bloc.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/currency/currency_cubit.dart';
import 'package:pigeon_planet/core/widgets/price_text.dart';

class CashbackHistoryPage extends StatelessWidget {
  const CashbackHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PromotionsBloc>()..add(PromotionsStarted()),
      child: _CashbackHistoryView(),
    );
  }
}

class _CashbackHistoryView extends StatelessWidget {
  const _CashbackHistoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: AppLocalizations.of(context).cashbackHistoryTitle,
        actions: [
          BlocBuilder<PromotionsBloc, PromotionsState>(
            buildWhen: (prev, curr) => prev.status != curr.status,
            builder: (context, state) => IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              onPressed: state.status == PromotionsStatus.loading
                  ? null
                  : () =>
                      context.read<PromotionsBloc>().add(PromotionsRefreshed()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<PromotionsBloc, PromotionsState>(
        builder: (context, state) {
          if (state.status == PromotionsStatus.loading ||
              state.status == PromotionsStatus.initial) {
            return Center(child: CircularProgressIndicator());
          }
          if (state.status == PromotionsStatus.error) {
            return _ErrorState(
              message: state.errorMessage ?? AppLocalizations.of(context).errorOccurred,
              onRetry: () =>
                  context.read<PromotionsBloc>().add(PromotionsRefreshed()),
            );
          }
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _BalanceCard(balance: state.balance),
              ),
              if (state.transactions.isEmpty)
                SliverFillRemaining(child: _EmptyState())
              else ...[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) =>
                          _TransactionTile(transaction: state.transactions[i]),
                      childCount: state.transactions.length,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _LoadMoreRow(
                    hasMore: state.hasMoreTx,
                    loading: state.loadingMoreTx,
                    onLoad: () => context
                        .read<PromotionsBloc>()
                        .add(PromotionsTxLoadMore()),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _LoadMoreRow extends StatelessWidget {
  final bool hasMore;
  final bool loading;
  final VoidCallback onLoad;

  const _LoadMoreRow({
    required this.hasMore,
    required this.loading,
    required this.onLoad,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasMore) return SizedBox(height: 24);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: loading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : TextButton(
                onPressed: onLoad,
                child: Text(AppLocalizations.of(context).loadMore),
              ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final double balance;
  const _BalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3DB54A), Color(0xFF2B8A3E)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.account_balance_wallet_rounded,
                color: Colors.white, size: 28),
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).cashbackBalanceTitle,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SizedBox(height: 4),
              Builder(
                builder: (context) {
                  final isArabic =
                      Localizations.localeOf(context).languageCode == 'ar';
                  final state = context.watch<CurrencyCubit>().state;
                  return Text(
                    state.formatIn(balance, state.currencyCode, isArabic: isArabic),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final CashbackTransactionModel transaction;
  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final color = isCredit ? AppColors.success : AppColors.error;
    final icon =
        isCredit ? Icons.add_circle_outline : Icons.remove_circle_outline;
    final sign = isCredit ? '+' : '-';

    final d = transaction.created;
    final dateStr =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final timeStr =
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.typeLabel,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if ((transaction.description ?? '').isNotEmpty) ...[
                    SizedBox(height: 2),
                    Text(
                      transaction.description!,
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  SizedBox(height: 2),
                  Text(
                    '$dateStr  $timeStr',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.textHint),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            Text(
              '$sign${context.priceString(transaction.amount)}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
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
            child: Icon(Icons.account_balance_wallet_outlined,
                color: AppColors.primary, size: 36),
          ),
          SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).noCashbackTransactionsYet,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary),
          ),
          SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).cashbackTransactionsWillAppear,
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
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary)),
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
