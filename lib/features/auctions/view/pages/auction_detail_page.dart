import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/widgets/local_datetime_text.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../core/utils/auction_labels.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../../feed/viewmodel/feed_bloc.dart';
import '../../../races/model/race_model.dart';
import '../../../races/view/widgets/race_rank_badge.dart';
import '../../model/auction_item_model.dart';
import '../../model/auction_model.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../../../sponsors/view/widgets/sponsors_section.dart';
import '../../../support/view/widgets/support_lock_dialog.dart';
import '../../../auction_boosts/view/widgets/auction_boost_sheet.dart';
import '../widgets/auction_reactivate_sheet.dart';
import '../widgets/raffle_result_card.dart';
import 'auction_edit_page.dart';
import 'auction_item_detail_page.dart';

class AuctionDetailPage extends StatelessWidget {
  final int auctionId;
  const AuctionDetailPage({super.key, required this.auctionId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              sl<AuctionsBloc>()..add(AuctionDetailRequested(auctionId)),
        ),
        BlocProvider(
          create: (_) => sl<FeedBloc>()..add(const FeedStarted()),
        ),
      ],
      child: const _AuctionOverviewView(),
    );
  }
}

/// Best (lowest) rank this bird has ever achieved across its race history,
/// or null if it has none yet (req #4: order/classify racing birds).
int? _bestRank(
  AuctionItemModel item,
  Map<String, List<RaceResultModel>> history,
) {
  final results = history[item.bird.ringNumber];
  if (results == null || results.isEmpty) return null;
  return results.map((r) => r.rank).reduce((a, b) => a < b ? a : b);
}

List<AuctionItemModel> _sortedByClassification(
  List<AuctionItemModel> items,
  Map<String, List<RaceResultModel>> history,
) {
  final sorted = List<AuctionItemModel>.from(items);
  sorted.sort((a, b) {
    final rankA = _bestRank(a, history);
    final rankB = _bestRank(b, history);
    if (rankA == null && rankB == null) return 0;
    if (rankA == null) return 1;
    if (rankB == null) return -1;
    return rankA.compareTo(rankB);
  });
  return sorted;
}

class _AuctionOverviewView extends StatelessWidget {
  const _AuctionOverviewView();

  void _confirmCancel(BuildContext context, int auctionId) {
    final l = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.cancelAuctionTitle),
        content: Text(l.cancelAuctionConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.back)),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuctionsBloc>().add(
                AuctionCancelRequested(auctionId),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(
              l.cancelAuctionTitle,
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, int auctionId) {
    final l = AppLocalizations.of(context);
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
              context.read<AuctionsBloc>().add(
                AuctionDeleteRequested(auctionId),
              );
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
          title: l.auctionDetails,
          actions: [
            BlocBuilder<AuctionsBloc, AuctionsState>(
              buildWhen: (p, c) =>
                  p.selectedAuction?.isOwner != c.selectedAuction?.isOwner ||
                  p.selectedAuction?.status != c.selectedAuction?.status ||
                  p.isCancelling != c.isCancelling ||
                  p.isUpdating != c.isUpdating ||
                  p.isDeleting != c.isDeleting,
              builder: (context, state) {
                final auction = state.selectedAuction;
                if (auction == null) return const SizedBox.shrink();
                final hasStarted = !DateTime.now().isBefore(auction.startTime);
                final isSettled = auction.status == 'cancelled' ||
                    auction.status == 'closed' ||
                    auction.status == 'ended';
                // Only a CANCELLED auction stays self-deletable after start
                // — CLOSED/ENDED auctions are never seller-deletable per
                // AuctionService._validate_auction_deletable, regardless of
                // bidders.
                final canDeleteAfterStart = auction.status == 'cancelled';
                final deleteLocked = hasStarted && !canDeleteAfterStart;
                // Reactivation stays available for any settled status with
                // zero bidders, per AuctionService._validate_auction_reactivatable.
                final canReactivate =
                    isSettled && auction.biddersCount == 0;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (auction.isOwner) ...[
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
                      if (!isSettled)
                        IconButton(
                          icon: const Icon(
                            Icons.rocket_launch_outlined,
                            color: Colors.white,
                          ),
                          tooltip: localizedText(
                            ar: 'صدارة المزاد',
                            en: 'Boost Auction',
                          ),
                          onPressed: () => showAuctionBoostSheet(
                            context,
                            auctionId: auction.id,
                          ),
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
                    if (auction.isOwner && auction.isActive)
                      IconButton(
                        icon: state.isCancelling
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.cancel_outlined,
                                color: Colors.white,
                              ),
                        tooltip: l.cancelAuctionTitle,
                        onPressed: state.isCancelling
                            ? null
                            : () => _confirmCancel(context, auction.id),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
        body: BlocConsumer<AuctionsBloc, AuctionsState>(
          // Only react to cancel completion — NOT to auction-loaded.
          // The single-bird redirect is handled in the builder to avoid
          // the listener falling through into cancel-completion logic
          // whenever a multi-bird auction loads.
          listenWhen: (p, c) => p.isCancelling && !c.isCancelling,
          listener: (context, state) {
            if (state.cancelError != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.cancelError!),
                  backgroundColor: AppColors.error,
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l.auctionCancelledSuccess),
                  backgroundColor: AppColors.success,
                ),
              );
              Navigator.pop(context);
            }
          },
          builder: (context, state) {
            if (state.status == AuctionsStatus.loading ||
                state.selectedAuction == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            if (state.status == AuctionsStatus.error) {
              return Center(
                child: Text(
                  state.errorMessage ?? l.errorOccurred,
                  style: const TextStyle(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              );
            }

            final auction = state.selectedAuction!;

            // Single-bird (single/pair/racing with 1 item): go directly to item detail.
            // Use addPostFrameCallback so the widget is mounted before navigating.
            if (auction.items.length == 1) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!context.mounted) return;
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider(create: (_) => sl<AuctionsBloc>()),
                        BlocProvider(
                          create: (_) =>
                              sl<FeedBloc>()..add(const FeedStarted()),
                        ),
                      ],
                      child: AuctionItemDetailPage(
                        auction: auction,
                        item: auction.items.first,
                        showAuctionDetails: true,
                      ),
                    ),
                  ),
                );
              });
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AuctionHeader(auction: auction),
                  const SizedBox(height: 12),
                  // The leading-position package used to be a tiny app-bar
                  // icon; sellers never noticed it. Offer it in plain view.
                  if (auction.isOwner &&
                      auction.status != 'cancelled' &&
                      auction.status != 'ended' &&
                      auction.status != 'closed' &&
                      !auction.isEnded) ...[
                    _BoostAuctionBanner(auctionId: auction.id),
                    const SizedBox(height: 12),
                  ],
                  if (auction.raffleWin != null) ...[
                    RaffleResultCard(
                      auction: auction,
                      raffleWin: auction.raffleWin!,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (auction.description.isNotEmpty) ...[
                    _DescriptionCard(text: auction.description),
                    const SizedBox(height: 12),
                  ],
                  if (auction.sellerTerms.isNotEmpty) ...[
                    _SellerTermsCard(terms: auction.sellerTerms),
                    const SizedBox(height: 12),
                  ],
                  SponsorsSection(sellerId: auction.sellerId),
                  const SizedBox(height: 12),
                  _SectionLabel(
                    label: l.birdsInThisAuction,
                    count: auction.items.length,
                  ),
                  const SizedBox(height: 8),
                  ...(auction.auctionType == 'racing'
                          ? _sortedByClassification(
                              auction.items,
                              state.raceHistoryByRingNumber,
                            )
                          : auction.items)
                      .map(
                        (item) => _AuctionItemCard(
                          auction: auction,
                          item: item,
                          bloc: context.read<AuctionsBloc>(),
                          rank: auction.auctionType == 'racing'
                              ? _bestRank(item, state.raceHistoryByRingNumber)
                              : null,
                        ),
                      ),
                  if (auction.events.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _SectionLabel(
                      label: l.auctionEventsLabel,
                      count: auction.events.length,
                    ),
                    const SizedBox(height: 8),
                    ...auction.events.map(
                      (event) => _AuctionEventRow(
                        title: localizedAuctionEventType(
                          event.eventType,
                          event.eventTypeDisplay,
                        ),
                        notes: event.notes,
                        created: event.created,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Boost (leading position) banner ───────────────────────────────────────────
class _BoostAuctionBanner extends StatelessWidget {
  final int auctionId;

  const _BoostAuctionBanner({required this.auctionId});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => showAuctionBoostSheet(context, auctionId: auctionId),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.rocket_launch_rounded,
                    color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizedText(
                          ar: 'ضع مزادك في الصدارة',
                          en: 'Put your auction in the lead',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        localizedText(
                          ar: 'باقة الصدارة تُظهر مزادك أولاً أمام المشترين.',
                          en: 'The leading package shows your auction first to buyers.',
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Auction header card ───────────────────────────────────────────────────────
class _AuctionEventRow extends StatelessWidget {
  final String title;
  final String notes;
  final DateTime? created;

  const _AuctionEventRow({
    required this.title,
    required this.notes,
    required this.created,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.history_rounded,
              size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    notes,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
                if (created != null) ...[
                  const SizedBox(height: 3),
                  LocalDateTimeText(
                    created!,
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuctionHeader extends StatefulWidget {
  final AuctionModel auction;
  const _AuctionHeader({required this.auction});

  @override
  State<_AuctionHeader> createState() => _AuctionHeaderState();
}

class _AuctionHeaderState extends State<_AuctionHeader> {
  Timer? _timer;
  int _ticksSinceRefresh = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
      // No websocket on this overview page (unlike the item detail page) —
      // poll every 20s so an auto-extended end_time or a seller closing the
      // auction elsewhere reaches this screen instead of ticking down
      // against a stale cached deadline until it wrongly shows "ended".
      _ticksSinceRefresh++;
      if (_ticksSinceRefresh >= 20) {
        _ticksSinceRefresh = 0;
        context.read<AuctionsBloc>().add(
          AuctionDetailSilentRefresh(widget.auction.id),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDate(DateTime dt) => context.localDateTimeString(dt);

  String _timeRemaining(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    if (widget.auction.status == 'cancelled' || widget.auction.status == 'closed') {
      return localizedAuctionStatus(widget.auction.status, l);
    }
    if (widget.auction.isEnded || widget.auction.endTime.isBefore(now)) return l.auctionEnded;
    final diff = widget.auction.endTime.difference(now);
    if (diff.inDays > 0) return l.daysRemaining(diff.inDays);
    if (diff.inHours > 0) return l.hoursRemaining(diff.inHours);
    if (diff.inMinutes > 0) return l.minutesRemaining(diff.inMinutes);
    return l.endingSoon;
  }

  String _statusLabel(BuildContext context) {
    final l = AppLocalizations.of(context);
    return localizedAuctionStatus(widget.auction.status, l);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auction = widget.auction;
    final statusColor = auction.isActive
        ? AppColors.primary
        : auction.isEnded
            ? AppColors.textSecondary
            : AppColors.blue;
    final statusLabel = _statusLabel(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── top row: title + type badge ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    auction.title,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                ),
                const SizedBox(width: 8),
                _Badge(
                    label: localizedAuctionType(auction.auctionType, AppLocalizations.of(context)),
                    color: AppColors.blue),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── status + seller ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _Badge(label: statusLabel, color: statusColor),
                const SizedBox(width: 10),
                const Icon(Icons.person_outline,
                    size: 15, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  auction.sellerNickname.isNotEmpty
                      ? auction.sellerNickname
                      : '—',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 10),

          // ── timing grid ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _InfoChip(
                  icon: Icons.access_time_rounded,
                  label: _timeRemaining(context),
                  color: auction.isActive
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                _InfoChip(
                  icon: Icons.calendar_today_rounded,
                  label: _formatDate(auction.endTime),
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── min increment + item count ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _InfoChip(
                  icon: Icons.trending_up_rounded,
                  label: l.minBidLabel(
                    context.ownerAwarePriceString(
                      auction.minBidIncrement,
                      auction.currency,
                      isOwner: auction.isOwner,
                    ),
                  ),
                  color: AppColors.orange,
                ),
                _InfoChip(
                  icon: Icons.filter_none_rounded,
                  label: l.birdCount(auction.items.length),
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Description card ──────────────────────────────────────────────────────────
class _DescriptionCard extends StatelessWidget {
  final String text;
  const _DescriptionCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.auctionDescriptionLabel,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Text(text,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5)),
        ],
      ),
    );
  }
}

// ── Seller terms card ─────────────────────────────────────────────────────────
class _SellerTermsCard extends StatelessWidget {
  const _SellerTermsCard({required this.terms});

  final List<dynamic> terms;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Text(
              l.shrwtAlbaya,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          ...terms.map((term) => Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      term.title as String,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      term.body as String,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ── Section label ─────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  final int count;
  const _SectionLabel({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10)),
            child: Text('$count',
                style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ── Per-item card ─────────────────────────────────────────────────────────────
class _AuctionItemCard extends StatelessWidget {
  final AuctionModel auction;
  final AuctionItemModel item;
  final AuctionsBloc bloc;
  final int? rank;

  const _AuctionItemCard({
    required this.auction,
    required this.item,
    required this.bloc,
    this.rank,
  });

  Color get _statusColor {
    if (item.status == 'sold') return AppColors.orange;
    if (item.status == 'unsold' || item.status == 'cancelled') {
      return AppColors.textSecondary;
    }
    if (auction.isActive) return AppColors.primary;
    if (auction.isEnded) return AppColors.textSecondary;
    return AppColors.blue;
  }

  String _statusLabel(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (item.status == 'sold') return l.statusSold;
    if (item.status == 'unsold') return l.statusUnsold;
    if (item.status == 'cancelled') return l.statusCancelled;
    if (auction.isActive) return l.statusActive;
    if (auction.isEnded) return l.statusEnded;
    return l.statusUpcoming;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bird = item.bird;
    final thumb = bird.mediaUrls.isNotEmpty ? bird.mediaUrls.first : null;
    final isDone = item.isSold ||
        item.status == 'unsold' ||
        item.status == 'cancelled';
    final statusLabel = _statusLabel(context);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(value: bloc),
              BlocProvider.value(value: context.read<FeedBloc>()),
            ],
            child: AuctionItemDetailPage(auction: auction, item: item),
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Stack(
          children: [
            Row(
          children: [
            // ── thumbnail ──
            Builder(builder: (context) {
              final tw = MediaQuery.sizeOf(context).width * 0.25;
              return ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(14)),
                child: thumb != null
                    ? Image.network(thumb,
                        width: tw,
                        height: tw * 1.1,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            _PlaceholderThumb(width: tw))
                    : _PlaceholderThumb(width: tw),
              );
            }),
            const SizedBox(width: 12),

            // ── info ──
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            bird.name.isNotEmpty
                                ? bird.name
                                : l.birdNumber(item.id),
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _Badge(
                            label: statusLabel,
                            color: _statusColor),
                        const SizedBox(width: 12),
                      ],
                    ),
                    if (bird.colour.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(bird.colour,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ],
                    if (item.pairedBird != null) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.favorite_rounded,
                              size: 11, color: AppColors.orange),
                          const SizedBox(width: 4),
                          Text(
                            item.pairedBird!.name,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.orange),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(l.currentPrice,
                                style: const TextStyle(
                                    fontSize: 11,
                                    color:
                                        AppColors.textSecondary)),
                            if (auction.isSilent &&
                                !auction.isOwner &&
                                item.status == 'active' &&
                                item.currentPrice == null)
                              Text(
                                l.silentPriceHiddenLabel,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            else if (item.currentPrice != null)
                              OwnerAwarePriceText(
                                item.currentPrice!,
                                item.currency,
                                isOwner: auction.isOwner,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary),
                              )
                            else
                              Text(
                                l.notAvailable2,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.gavel_rounded,
                            size: 13,
                            color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          l.bidCountLabel(item.bids.length),
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.chevron_left_rounded,
                            size: 16,
                            color: AppColors.textHint),
                        Text(l.details,
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textHint)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (auction.auctionType == 'racing')
          Positioned(
            top: 8,
            right: 8,
            child: RaceRankBadge(rank: rank, size: 26),
          ),
        if (isDone) ...[
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                  color: Colors.black.withValues(alpha: 0.06)),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: item.isSold
                    ? AppColors.primary.withValues(alpha: 0.88)
                    : AppColors.textSecondary.withValues(alpha: 0.88),
                borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(14)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    item.isSold
                        ? Icons.check_circle_rounded
                        : Icons.block_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    statusLabel,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
        ),
      ),
    );
  }
}

class _PlaceholderThumb extends StatelessWidget {
  final double? width;
  const _PlaceholderThumb({this.width});

  @override
  Widget build(BuildContext context) {
    final w = width ?? MediaQuery.sizeOf(context).width * 0.25;
    return Container(
      width: w,
      height: w * 1.1,
      color: AppColors.primaryLight,
      child: const Icon(Icons.flutter_dash_rounded,
          color: AppColors.primary, size: 36),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────
class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color)),
      );
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500)),
        ],
      );
}
