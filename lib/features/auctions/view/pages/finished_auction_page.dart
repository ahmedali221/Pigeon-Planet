import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/utils/auction_labels.dart';
import '../../../../../core/widgets/home_list_controls.dart';
import '../../../../../core/widgets/local_datetime_text.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../feed/viewmodel/feed_bloc.dart';
import '../../../chat/view/pages/chat_room_page.dart';
import '../../../chat/viewmodel/chat_bloc.dart';
import '../../../ratings/view/widgets/ratings_section.dart';
import '../../../support/view/widgets/support_lock_dialog.dart';
import '../../model/auction_item_model.dart';
import '../../model/auction_model.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../widgets/auction_reactivate_sheet.dart';
import 'auction_edit_page.dart';
import 'auction_item_detail_page.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Seller-facing view of a finished auction: every item with its final
/// price, sale status, and winner. Read-only — no bidding UI.
class FinishedAuctionPage extends StatelessWidget {
  final int auctionId;

  const FinishedAuctionPage({super.key, required this.auctionId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              sl<AuctionsBloc>()..add(AuctionDetailRequested(auctionId)),
        ),
        BlocProvider(create: (_) => sl<FeedBloc>()..add(const FeedStarted())),
      ],
      child: const _FinishedAuctionView(),
    );
  }
}

class _FinishedAuctionView extends StatelessWidget {
  const _FinishedAuctionView();

  void _confirmDelete(BuildContext context, int auctionId) {
    final l = AppLocalizations.of(context);
    final bloc = context.read<AuctionsBloc>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.deleteAuctionTitle),
        content: Text(l.deleteAuctionConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l.back),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              bloc.add(AuctionDeleteRequested(auctionId));
            },
            child: Text(
              l.delete,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return BlocListener<AuctionsBloc, AuctionsState>(
      listenWhen: (previous, current) =>
          previous.isDeleting && !current.isDeleting,
      listener: (context, state) {
        if (state.deleteError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.deleteError!),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.auctionDeletedSuccess),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: PPWAppBar(
          title: l.finishedAuctions,
          actions: [
            BlocBuilder<AuctionsBloc, AuctionsState>(
              buildWhen: (p, c) =>
                  p.selectedAuction?.isOwner != c.selectedAuction?.isOwner ||
                  p.selectedAuction?.status != c.selectedAuction?.status ||
                  p.selectedAuction?.biddersCount !=
                      c.selectedAuction?.biddersCount ||
                  p.isDeleting != c.isDeleting,
              builder: (context, state) {
                final auction = state.selectedAuction;
                if (auction == null || !auction.isOwner) {
                  return const SizedBox.shrink();
                }
                final hasStarted = !DateTime.now().isBefore(auction.startTime);
                final isSettled =
                    auction.status == 'cancelled' ||
                    auction.status == 'closed' ||
                    auction.status == 'ended';
                // Only a CANCELLED auction stays self-deletable after start
                // — CLOSED/ENDED auctions are never seller-deletable per
                // AuctionService._validate_auction_deletable, regardless of
                // bidders.
                final canDeleteAfterStart = auction.status == 'cancelled';
                final deleteLocked = hasStarted && !canDeleteAfterStart;
                // Reactivation stays available for any settled status with
                // zero bidders, per
                // AuctionService._validate_auction_reactivatable.
                final canReactivate = isSettled && auction.biddersCount == 0;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                      ),
                      tooltip: l.edit,
                      onPressed: () {
                        if (hasStarted) {
                          showSupportLockDialog(
                            context,
                            message: l.auctionLockedAfterStartNote,
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider.value(
                              value: context.read<AuctionsBloc>(),
                              child: AuctionEditPage(auction: auction),
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: state.isDeleting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                            ),
                      tooltip: l.delete,
                      onPressed: state.isDeleting
                          ? null
                          : () {
                              if (deleteLocked) {
                                showSupportLockDialog(
                                  context,
                                  message: l.auctionLockedAfterStartNote,
                                );
                                return;
                              }
                              _confirmDelete(context, auction.id);
                            },
                    ),
                    if (canReactivate)
                      IconButton(
                        icon: const Icon(
                          Icons.restart_alt_rounded,
                          color: Colors.white,
                        ),
                        tooltip: l.reactivateAuction,
                        onPressed: () => showReactivateAuctionSheet(
                          context,
                          auctionId: auction.id,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<AuctionsBloc, AuctionsState>(
          builder: (context, state) {
            if (state.status == AuctionsStatus.loading ||
                state.selectedAuction == null) {
              if (state.status == AuctionsStatus.error) {
                return Center(
                  child: Text(
                    state.errorMessage ?? l.errorOccurred,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final auction = state.selectedAuction!;
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async => context.read<AuctionsBloc>().add(
                AuctionDetailRequested(auction.id),
              ),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _AuctionSummaryCard(auction: auction),
                  const SizedBox(height: 16),
                  Text(
                    l.auctionItemsAndWinners,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 10),
                  HomeResponsiveGrid(
                    itemCount: auction.items.length,
                    columnsFor: (w) => w >= 1000 ? 3 : (w >= 620 ? 2 : 1),
                    itemBuilder: (context, i) => _FinishedItemTile(
                      auction: auction,
                      item: auction.items[i],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Auction summary header ────────────────────────────────────────────────────
class _AuctionSummaryCard extends StatelessWidget {
  final AuctionModel auction;

  const _AuctionSummaryCard({required this.auction});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = auction;
    final soldCount = a.items.where((i) => i.winnerId != null).length;
    final endDate = context.localDateTimeString(a.endTime, showTime: false);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  localizedAuctionStatus(a.status, l),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.event_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                l.endedOnDate(endDate),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 14),
              const Icon(
                Icons.sell_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                '${l.statusSold}: $soldCount / ${a.items.length}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── One finished item: bird, final price, status, winner ─────────────────────
class _FinishedItemTile extends StatelessWidget {
  final AuctionModel auction;
  final AuctionItemModel item;

  const _FinishedItemTile({required this.auction, required this.item});

  String _statusLabel(AppLocalizations l) {
    switch (item.status) {
      case 'sold':
        return l.statusSold;
      case 'unsold':
        return l.statusUnsold;
      case 'reserved':
        return l.statusReservedItem;
      case 'awaiting_deposit':
        return l.statusAwaitingDeposit;
      case 'cancelled':
        return l.statusCancelled;
      default:
        return localizedAuctionStatus(item.status, l);
    }
  }

  Color get _statusColor {
    switch (item.status) {
      case 'sold':
        return AppColors.primary;
      case 'reserved':
      case 'awaiting_deposit':
        return AppColors.orange;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final thumb = item.bird.mediaUrls.isNotEmpty
        ? item.bird.mediaUrls.first
        : null;
    final hasWinner = item.winnerId != null;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(value: context.read<AuctionsBloc>()),
              BlocProvider.value(value: context.read<FeedBloc>()),
            ],
            child: AuctionItemDetailPage(auction: auction, item: item),
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // thumbnail (rightmost in RTL)
            ClipRRect(
              borderRadius: const BorderRadiusDirectional.horizontal(
                start: Radius.circular(13),
              ).resolve(Directionality.of(context)),
              child: SizedBox(
                width: 86,
                height: 96,
                child: thumb != null
                    ? Image.network(
                        thumb,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: AppColors.primaryLight,
                          child: const Icon(
                            Icons.flutter_dash,
                            color: AppColors.primary,
                            size: 30,
                          ),
                        ),
                      )
                    : Container(
                        color: AppColors.primaryLight,
                        child: const Icon(
                          Icons.flutter_dash,
                          color: AppColors.primary,
                          size: 30,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            // info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.bird.ringNumber.isNotEmpty
                                ? item.bird.ringNumber
                                : item.bird.name,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _statusLabel(l),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${l.finalPriceLabel}: ',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Expanded(
                          child: OwnerAwarePriceText(
                  item.currentPrice!,
                            item.currency,
                            isOwner: false,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                            approxStyle: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          hasWinner
                              ? Icons.emoji_events_rounded
                              : Icons.person_off_rounded,
                          size: 14,
                          color: hasWinner
                              ? AppColors.orange
                              : AppColors.textHint,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            hasWinner
                                ? l.winnerLabel(item.winnerUsername ?? '—')
                                : l.noWinner,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: hasWinner
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: hasWinner
                                  ? AppColors.textPrimary
                                  : AppColors.textHint,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (hasWinner && auction.isOwner) ...[
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) => sl<ChatBloc>()
                                ..add(const ChatStarted(profileType: 'Seller')),
                              child: ChatRoomPage(
                                receiverProfileId: item.winnerId!,
                                partnerNickname: item.winnerUsername ?? '',
                              ),
                            ),
                          ),
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 16,
                        ),
                        label: Text(
                          localizedText(
                            ar: 'قم بالتواصل عبر الرسائل',
                            en: 'Contact via messages',
                          ),
                          style: const TextStyle(fontSize: 11),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                    if (hasWinner &&
                        auction.isOwner &&
                        item.isPaymentApproved &&
                        item.isReceiptConfirmed) ...[
                      const SizedBox(height: 2),
                      TextButton.icon(
                        onPressed: () => showCustomerRatingSheet(
                          context,
                          customerId: item.winnerId!,
                        ),
                        icon: const Icon(
                          Icons.star_outline_rounded,
                          size: 16,
                        ),
                        label: Text(
                          localizedText(ar: 'تقييم المشتري', en: 'Rate buyer'),
                          style: const TextStyle(fontSize: 11),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: Icon(
                Icons.chevron_left_rounded,
                color: AppColors.textHint,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
