import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../model/bid_model.dart';
import '../../viewmodel/auctions_bloc.dart';
import 'my_wins_page.dart';

class MyBidsPage extends StatelessWidget {
  const MyBidsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<AuctionsBloc>()..add(const AuctionMyBidsLoadRequested()),
      child: const _MyBidsView(),
    );
  }
}

class _MyBidsView extends StatelessWidget {
  const _MyBidsView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: l.myBids,
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context).auction34,
            icon: const Icon(Icons.emoji_events_rounded, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyWinsPage()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<AuctionsBloc, AuctionsState>(
        buildWhen: (p, c) =>
            p.myBids != c.myBids ||
            p.myBidsLoading != c.myBidsLoading ||
            p.myBidsLoadingMore != c.myBidsLoadingMore ||
            p.myBidsHasMore != c.myBidsHasMore,
        builder: (context, state) {
          if (state.myBidsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (state.myBids.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.gavel_rounded, size: 56, color: AppColors.border),
                  const SizedBox(height: 12),
                  Text(
                    l.noBidsYet,
                    style: const TextStyle(
                        fontSize: 15, color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.myBids.length + (state.myBidsHasMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              if (i == state.myBids.length) {
                return _LoadMoreButton(
                  loading: state.myBidsLoadingMore,
                  onPressed: () => context
                      .read<AuctionsBloc>()
                      .add(const AuctionMyBidsLoadMoreRequested()),
                );
              }
              return _BidCard(bid: state.myBids[i]);
            },
          );
        },
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onPressed;

  const _LoadMoreButton({required this.loading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(AppLocalizations.of(context).loadMore),
      ),
    );
  }
}

class _BidCard extends StatelessWidget {
  final BidModel bid;
  const _BidCard({required this.bid});

  String _formatDate(DateTime dt) =>
      '${dt.day}/${dt.month}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: bid.isWinningBid
            ? Border.all(
                color: AppColors.primary.withValues(alpha: 0.5), width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bid.isWinningBid
                  ? AppColors.primaryLight
                  : AppColors.pageBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              bid.isWinningBid
                  ? Icons.emoji_events_rounded
                  : Icons.gavel_rounded,
              color: bid.isWinningBid
                  ? AppColors.primary
                  : AppColors.textSecondary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bid.auctionTitle != null && bid.auctionTitle!.isNotEmpty)
                  Text(
                    bid.auctionTitle!,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    PriceText(
                      bid.amount,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: bid.isWinningBid
                              ? AppColors.primary
                              : AppColors.textPrimary),
                    ),
                    if (bid.isWinningBid) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          l.winningBid,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _formatDate(bid.created),
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
