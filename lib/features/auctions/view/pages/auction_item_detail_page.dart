import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/network/auction_item_socket_service.dart';
import '../../../../../core/network/token_storage.dart';
import '../../../../../core/utils/auction_labels.dart';
import '../../../../../core/widgets/local_datetime_text.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../../../../core/widgets/price_text.dart';
import '../../../../../core/widgets/seller_follow_button.dart';
import '../../../../../core/currency/currency_catalog.dart';
import '../../model/auction_bird_model.dart';
import '../../model/auction_item_model.dart';
import '../../model/bid_model.dart';
import '../../model/auction_model.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../feed/viewmodel/feed_bloc.dart';
import '../widgets/deposit_review_card.dart';
import 'auction_won_page.dart';
import '../widgets/auction_bids_section.dart';
import '../widgets/auction_bird_info_section.dart';
import '../widgets/auction_chat_section.dart';
import '../widgets/auction_description_section.dart';
import '../widgets/auction_details_grid.dart';
import '../widgets/auction_end_countdown_banner.dart';
import '../widgets/auction_media_section.dart';
// import '../widgets/auction_reviews_section.dart';
// import '../widgets/auction_verification_row.dart';
import '../../../races/model/race_model.dart';
// import '../../../races/view/widgets/race_results_table.dart'; // official race results placeholder — commented out
import '../../../sponsors/view/widgets/sponsors_section.dart';
import '../../../support/view/widgets/support_lock_dialog.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../../auction_boosts/view/widgets/auction_boost_sheet.dart';
import '../widgets/auction_reactivate_sheet.dart';
import '../widgets/raffle_result_card.dart';
import 'auction_bird_form_page.dart';
import 'auction_edit_page.dart';

class AuctionItemDetailPage extends StatefulWidget {
  final AuctionModel auction;
  final AuctionItemModel item;
  final bool showAuctionDetails;

  const AuctionItemDetailPage({
    super.key,
    required this.auction,
    required this.item,
    this.showAuctionDetails = false,
  });

  @override
  State<AuctionItemDetailPage> createState() => _AuctionItemDetailPageState();
}

class _AuctionItemDetailPageState extends State<AuctionItemDetailPage> {
  int _currentImage = 0;
  Timer? _startCheckTimer;
  late final AuctionItemSocketService _itemSocket;
  StreamSubscription<Map<String, dynamic>>? _itemSocketSub;

  String? _pendingBirdAction;

  @override
  void initState() {
    super.initState();
    context.read<AuctionsBloc>().add(
      AuctionItemDetailRequested(
        itemId: widget.item.id,
        birdId: widget.item.bird.id,
      ),
    );
    // While the auction hasn't started yet, tick every second so the
    // "starts in" countdown stays live, and once start_time passes,
    // automatically flip the UI to the bidding controls (no manual refresh
    // needed) and pull fresh price/bid data from the backend.
    if (DateTime.now().isBefore(widget.auction.startTime)) {
      _startCheckTimer = Timer.periodic(
        const Duration(seconds: 1),
        _onStartCheckTick,
      );
    }
    // Live bidders feed — a WebSocket push (not a poll) tells us someone
    // else placed a bid; shared with AuctionChatSection below for live
    // comments over the same connection.
    _itemSocket = AuctionItemSocketService(
      itemId: widget.item.id,
      tokenStorage: sl<TokenStorage>(),
    )..connect();
    _itemSocketSub = _itemSocket.messages.listen(_onItemSocketMessage);
  }

  void _onItemSocketMessage(Map<String, dynamic> message) {
    if (message['type'] == 'auction.bid' ||
        message['type'] == 'auction.private_refresh' ||
        message['type'] == 'auction.result') {
      context.read<AuctionsBloc>().add(
        AuctionItemBidsPollTick(widget.item.id, auctionId: widget.auction.id),
      );
      if (message['type'] == 'auction.result') {
        context.read<AuctionsBloc>().add(
          AuctionItemDetailRequested(
            itemId: widget.item.id,
            birdId: widget.item.bird.id,
          ),
        );
      }
    }
  }

  void _onStartCheckTick(Timer timer) {
    if (!mounted) {
      timer.cancel();
      return;
    }
    final started = !DateTime.now().isBefore(widget.auction.startTime);
    if (started) {
      timer.cancel();
      context.read<AuctionsBloc>().add(
        AuctionItemDetailRequested(
          itemId: widget.item.id,
          birdId: widget.item.bird.id,
        ),
      );
    }
    setState(() {});
  }

  @override
  void dispose() {
    _startCheckTimer?.cancel();
    _itemSocketSub?.cancel();
    unawaited(_itemSocket.dispose());
    super.dispose();
  }

  String _fmt(double v) {
    if (v == 0) return '0';
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write(',');
      buf.write(s[i]);
      count++;
    }
    return buf.toString().split('').reversed.join();
  }

  /// Unique rival bidders (by username) on this item, excluding the
  /// challenger's own top bid — `bidder`/id is masked for non-owners (see
  /// `BidSerializer`), so the only thing a challenger can reference another
  /// bidder by is one of their visible bid rows.
  List<BidModel> _rivalBidsFor(List<BidModel> bids, double myTopAmount) {
    final seenUsernames = <String>{};
    final rivals = <BidModel>[];
    for (final bid in bids) {
      if (bid.amount == myTopAmount) continue;
      final username = bid.bidderUsername;
      if (username == null || !seenUsernames.add(username)) continue;
      rivals.add(bid);
    }
    return rivals;
  }

  void _showChallengePicker(int itemId, List<BidModel> rivals) {
    final l = AppLocalizations.of(context);
    if (rivals.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.challengeBidderNoRivals)));
      return;
    }
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                l.challengeBidderTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l.challengeBidderPrompt,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ...rivals.map(
              (bid) => ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(Icons.person_rounded, color: AppColors.primary),
                ),
                title: Text(bid.bidderUsername ?? ''),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.read<AuctionsBloc>().add(
                    AuctionBidderChallengeSent(
                      itemId: itemId,
                      targetBidId: bid.id,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// نظام الخصوم (Rival System) — pick another bidder as your rival; you're
  /// alerted whenever they bid again, and earn bonus points if you win the
  /// item while they were also bidding on it. Same identity-masking as the
  /// challenge picker above — reference a rival only via their visible bid.
  /// Two tabs in the same sheet: pick/change a rival, and see who (if
  /// anyone) is currently picked — reopening no longer looks identical
  /// regardless of whether a pick already exists.
  void _showRivalPicker(
    int itemId,
    List<BidModel> rivals,
    RivalPickModel? currentPick,
  ) {
    final bloc = context.read<AuctionsBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => BlocProvider.value(
        value: bloc,
        child: _RivalPickerSheet(
          itemId: itemId,
          rivals: rivals,
          initialPick: currentPick,
        ),
      ),
    );
  }

  Map<String, dynamic> _buildData([
    AuctionItemModel? selectedItem,
    AuctionModel? auctionOverride,
  ]) {
    final item = selectedItem ?? widget.item;
    final auction = auctionOverride ?? widget.auction;
    final bird = item.bird;
    final startingPrice = item.startingPrice;
    final currentPrice = item.currentPrice;
    final savings = currentPrice != null && currentPrice > startingPrice
        ? currentPrice - startingPrice
        : 0.0;
    final discountPercent = startingPrice > 0
        ? ((savings / startingPrice) * 100).round()
        : 0;

    final age = AppLocalizations.of(context).notSpecified;

    return {
      'name': bird.name.isNotEmpty ? bird.name : auction.title,
      'breed': bird.colour.isNotEmpty ? bird.colour : '—',
      'isLimited': auction.isActive && !auction.isEnded,
      'age': age,
      'location': AppLocalizations.of(context).notAvailable2,
      'breeder': auction.sellerNickname.isNotEmpty
          ? auction.sellerNickname
          : '—',
      'hasCertifiedPedigree': true,
      'hasDNA': true,
      'hasHealthGuarantee': true,
      'originalPrice': _fmt(startingPrice),
      'discountedPrice': currentPrice == null
          ? AppLocalizations.of(context).silentPriceHiddenLabel
          : _fmt(currentPrice),
      'discountPercent': discountPercent,
      'savings': _fmt(savings),
      'liveViewers': 0,
      'todayRequests': 0,
      'description': auction.description.isNotEmpty
          ? auction.description
          : AppLocalizations.of(context).no,
      'ringNumber': bird.ringNumber,
      'gender': bird.gender,
      'approximatePrice': bird.approximatePrice != null
          ? context.dualPriceString(
              double.tryParse(bird.approximatePrice!) ?? 0,
              auction.currency,
            )
          : null,
      'ageLabel': bird.ageLabel,
      'fatherLabel': bird.father?.label,
      'motherLabel': bird.mother?.label,
    };
  }

  void _showBidDialog(
    BuildContext context, [
    AuctionItemModel? selectedItem,
    AuctionModel? auctionOverride,
  ]) {
    final item = selectedItem ?? widget.item;
    final auction = auctionOverride ?? widget.auction;
    final minBid = item.minNextBid(
      isSilent: auction.isSilent,
      minBidIncrement: auction.minBidIncrement,
    );
    final bloc = context.read<AuctionsBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => BlocProvider.value(
        value: bloc,
        child: _BidSheet(item: item, auction: auction, minBid: minBid),
      ),
    );
  }

  bool get _hasAuctionStarted =>
      !DateTime.now().isBefore(widget.auction.startTime);

  Future<void> _editBird(AuctionBirdModel bird) async {
    final l = AppLocalizations.of(context);
    if (_hasAuctionStarted) {
      await showSupportLockDialog(
        context,
        message: l.birdLockedAfterAuctionStartNote,
      );
      return;
    }

    final data = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(builder: (_) => AuctionBirdFormPage(initial: bird)),
    );
    if (data == null || !mounted) return;
    setState(() => _pendingBirdAction = 'edit');
    context.read<AuctionsBloc>().add(
      AuctionBirdUpdateRequested(id: bird.id, data: data),
    );
  }

  void _requestBirdDelete(AuctionBirdModel bird) {
    final l = AppLocalizations.of(context);
    if (_hasAuctionStarted) {
      showSupportLockDialog(
        context,
        message: l.birdLockedAfterAuctionStartNote,
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.deleteBirdTitle),
        content: Text(l.deleteBirdConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l.back),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              setState(() => _pendingBirdAction = 'delete');
              context.read<AuctionsBloc>().add(
                AuctionBirdDeleteRequested(bird.id),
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

  void _confirmDeleteAuction(BuildContext context, int auctionId) {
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
    final d = _buildData();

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
          title: d['name'] as String,
          actions: widget.auction.isOwner
              ? [
                  BlocBuilder<AuctionsBloc, AuctionsState>(
                    buildWhen: (previous, current) =>
                        previous.isManagingBird != current.isManagingBird ||
                        previous.selectedItemDetail?.bird !=
                            current.selectedItemDetail?.bird ||
                        previous.isDeleting != current.isDeleting,
                    builder: (context, state) {
                      final bird =
                          state.selectedItemDetail?.bird ?? widget.item.bird;
                      final auction = widget.auction;
                      final hasStarted = _hasAuctionStarted;
                      final isSettled =
                          auction.status == 'cancelled' ||
                          auction.status == 'closed' ||
                          auction.status == 'ended';
                      // Only a CANCELLED auction stays self-deletable after
                      // start — CLOSED/ENDED auctions are never
                      // seller-deletable per
                      // AuctionService._validate_auction_deletable.
                      final canDeleteAfterStart = auction.status == 'cancelled';
                      final deleteLocked = hasStarted && !canDeleteAfterStart;
                      final canReactivate =
                          isSettled && auction.biddersCount == 0;
                      if (state.isManagingBird) {
                        return const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        );
                      }
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Colors.white,
                            ),
                            tooltip: AppLocalizations.of(context).edit,
                            onPressed: () => _editBird(bird),
                          ),
                          if (!isSettled)
                            IconButton(
                              icon: const Icon(
                                Icons.rocket_launch_outlined,
                                color: Colors.white,
                              ),
                              tooltip: localizedText(
                                ar: 'إبراز المزاد',
                                en: 'Boost Auction',
                              ),
                              onPressed: () => showAuctionBoostSheet(
                                context,
                                auctionId: auction.id,
                              ),
                            ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                            ),
                            tooltip: AppLocalizations.of(context).delete,
                            onPressed: () => _requestBirdDelete(bird),
                          ),
                          PopupMenuButton<String>(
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
                                    Icons.gavel_rounded,
                                    color: Colors.white,
                                  ),
                            tooltip: l.auctionDetails,
                            onSelected: state.isDeleting
                                ? null
                                : (value) {
                                    if (value == 'edit_auction') {
                                      if (hasStarted) {
                                        showSupportLockDialog(
                                          context,
                                          message:
                                              l.auctionLockedAfterStartNote,
                                        );
                                        return;
                                      }
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => BlocProvider.value(
                                            value: context.read<AuctionsBloc>(),
                                            child: AuctionEditPage(
                                              auction: auction,
                                            ),
                                          ),
                                        ),
                                      );
                                    } else if (value == 'delete_auction') {
                                      if (deleteLocked) {
                                        showSupportLockDialog(
                                          context,
                                          message:
                                              l.auctionLockedAfterStartNote,
                                        );
                                        return;
                                      }
                                      _confirmDeleteAuction(
                                        context,
                                        auction.id,
                                      );
                                    } else if (value == 'reactivate_auction') {
                                      showReactivateAuctionSheet(
                                        context,
                                        auctionId: auction.id,
                                      );
                                    }
                                  },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'edit_auction',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.edit_calendar_outlined,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(l.editAuction),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete_auction',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete_forever_outlined,
                                      size: 18,
                                      color: Colors.red.shade400,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l.deleteAuctionTitle,
                                      style: TextStyle(
                                        color: Colors.red.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (canReactivate)
                                PopupMenuItem(
                                  value: 'reactivate_auction',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.restart_alt_rounded,
                                        size: 18,
                                        color: AppColors.success,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l.reactivateAuction,
                                        style: TextStyle(
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ]
              : null,
        ),
        body: MultiBlocListener(
          listeners: [
            BlocListener<AuctionsBloc, AuctionsState>(
              listenWhen: (p, c) => p.challengeSentTick != c.challengeSentTick,
              listener: (context, state) =>
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context).challengeBidderSent,
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  ),
            ),
            BlocListener<AuctionsBloc, AuctionsState>(
              listenWhen: (p, c) =>
                  c.challengeError != null &&
                  p.challengeError != c.challengeError,
              listener: (context, state) =>
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.challengeError!),
                      backgroundColor: AppColors.error,
                    ),
                  ),
            ),
            BlocListener<AuctionsBloc, AuctionsState>(
              listenWhen: (p, c) => p.rivalPickedTick != c.rivalPickedTick,
              listener: (context, state) =>
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppLocalizations.of(context).pickRivalSent),
                      backgroundColor: AppColors.success,
                    ),
                  ),
            ),
            BlocListener<AuctionsBloc, AuctionsState>(
              listenWhen: (p, c) =>
                  c.pickRivalError != null &&
                  p.pickRivalError != c.pickRivalError,
              listener: (context, state) =>
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.pickRivalError!),
                      backgroundColor: AppColors.error,
                    ),
                  ),
            ),
          ],
          child: BlocConsumer<AuctionsBloc, AuctionsState>(
            listenWhen: (p, c) =>
                (p.isBidding && !c.isBidding) ||
                (p.isClosing && !c.isClosing) ||
                (p.isManagingBird && !c.isManagingBird),
            listener: (context, state) {
              if (_pendingBirdAction != null && !state.isManagingBird) {
                final action = _pendingBirdAction;
                setState(() => _pendingBirdAction = null);
                if (state.birdManageError != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.birdManageError!),
                      backgroundColor: AppColors.error,
                    ),
                  );
                } else if (action == 'delete') {
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(context);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context).birdDeletedSuccess,
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context).birdUpdatedSuccess,
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  context.read<AuctionsBloc>().add(
                    AuctionItemDetailRequested(
                      itemId: widget.item.id,
                      birdId: widget.item.bird.id,
                    ),
                  );
                }
                return;
              }
              if (state.isBidding || state.isClosing) return;
              if (state.closeError != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.closeError!),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              if (state.closeSucceeded) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppLocalizations.of(context).migratedText024),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              if (state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage!),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } else if (!state.isBidding) {
                // A bid placed within the final 5 minutes always earns gold
                // points + an "Ignites the Ending" badge server-side (see
                // RewardEngine._handle_bid_placed) — celebrate it here using
                // the same fixed window/points the backend uses.
                final withinLastFive =
                    widget.auction.endTime.difference(DateTime.now()) <=
                    const Duration(minutes: 5);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      withinLastFive
                          ? AppLocalizations.of(
                              context,
                            ).goldenPointsEarnedToast(5)
                          : AppLocalizations.of(context).bidSuccessful,
                    ),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            builder: (context, state) {
              final item = state.selectedItemDetail ?? widget.item;
              // Prefer the bloc's reconciled auction (kept fresh by every bid
              // poll tick) over the static widget.auction snapshot — an
              // auto-extended end_time otherwise never reaches a page that's
              // been open since before the extension happened.
              final auction = state.selectedAuction?.id == widget.auction.id
                  ? state.selectedAuction!
                  : widget.auction;
              final contentData = _buildData(item, auction);
              final sellerId = auction.sellerId;
              final sellerIsBlocked =
                  sellerId != null &&
                  context.select<FeedBloc, bool>(
                    (bloc) => bloc.state.blockedProfileIds.contains(sellerId),
                  );
              final now = DateTime.now();
              final auctionStarted = !now.isBefore(auction.startTime);
              final auctionEnded = now.isAfter(auction.endTime);
              // status guard: once the item settles (seller ended the auction
              // early, sold, unsold…), bidding controls must disappear even if
              // the original end_time is still in the future.
              final canBid =
                  auctionStarted &&
                  !auctionEnded &&
                  item.status == 'active' &&
                  !auction.isOwner &&
                  !sellerIsBlocked;
              final myProfileId = context.select<AuthBloc, int?>((bloc) {
                final s = bloc.state;
                if (s is AuthSuccess) return s.user.profileId;
                if (s is AuthSwitchingProfile) return s.user.profileId;
                if (s is AuthProfileSwitchFailure) return s.user.profileId;
                return null;
              });
              final iAmWinner =
                  item.winnerId != null && item.winnerId == myProfileId;
              // Bidder Duel eligibility (spec §3.4): current highest bidder,
              // within the final 10 minutes. Client-side is a UI convenience
              // only — the backend re-validates all of this authoritatively.
              final iAmHighestBidder =
                  item.hasBids == true &&
                  item.myBidAmount != null &&
                  item.currentPrice != null &&
                  item.myBidAmount == item.currentPrice;
              final timeToEnd = auction.endTime.difference(now);
              final canChallenge =
                  !auction.isSilent &&
                  canBid &&
                  iAmHighestBidder &&
                  timeToEnd > Duration.zero &&
                  timeToEnd <= const Duration(minutes: 10);
              final rivalBids = item.currentPrice == null
                  ? const <BidModel>[]
                  : _rivalBidsFor(state.itemBids, item.currentPrice!);
              // نظام الخصوم (Rival System): any bidder on this item (not just
              // the current highest one) may pick a rival, any time the item
              // is still active — no last-minutes window unlike the duel.
              // Not available on silent items: bids aren't visible to pick a
              // rival from, and the backend blocks it outright.
              final canPickRival =
                  !auction.isSilent &&
                  canBid &&
                  item.myBidAmount != null &&
                  item.isActive;
              final myRivalBids = _rivalBidsFor(
                state.itemBids,
                item.myBidAmount ?? -1,
              );
              final winHasFollowUp =
                  item.isAwaitingDeposit ||
                  item.isReserved ||
                  item.status == 'sold';
              return Stack(
                children: [
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.showAuctionDetails) ...[
                          _AuctionSummaryStrip(auction: auction),
                          const SizedBox(height: 8),
                        ],
                        AuctionMediaSection(
                          currentImage: _currentImage,
                          isFavorite: item.isFavorited,
                          onPageChanged: (i) =>
                              setState(() => _currentImage = i),
                          onFavorite: () => context.read<AuctionsBloc>().add(
                            AuctionItemFavoriteToggled(
                              itemId: item.id,
                              currentlyFavorited: item.isFavorited,
                            ),
                          ),
                          imageUrls: item.bird.mediaUrls,
                          videoUrl: item.bird.videoUrl,
                        ),
                        if (canBid)
                          AuctionEndCountdownBanner(endTime: auction.endTime),
                        if (canBid && item.myChallengesReceived.isNotEmpty)
                          _ChallengeReceivedBanner(
                            count: item.myChallengesReceived.length,
                          ),
                        if (auction.targetAmount != null)
                          _AuctionTargetBadge(auction: auction),
                        if (auction.raffleWin != null) ...[
                          const SizedBox(height: 8),
                          RaffleResultCard(
                            auction: auction,
                            raffleWin: auction.raffleWin!,
                          ),
                        ],
                        AuctionBirdInfoSection(data: contentData),
                        // ── Paired bird (pair auctions only) ───────────────────
                        if (item.pairedBird != null) ...[
                          const SizedBox(height: 12),
                          _PairedBirdCard(
                            bird: item.pairedBird!,
                            data: _buildBirdInfoData(item.pairedBird!),
                          ),
                        ],
                        if (auction.auctionType == 'racing') ...[
                          const SizedBox(height: 12),
                          _RaceHistoryCard(
                            results:
                                state.raceHistoryByRingNumber[item
                                    .bird
                                    .ringNumber] ??
                                const [],
                            loading: state.isLoadingRaceHistory,
                            sellerRecords: item.bird.raceRecords,
                          ),
                        ],
                        // Verification badges (certified pedigree / DNA / health
                        // guarantee) hidden — the source fields were hardcoded
                        // to true for every item, not backed by real data.
                        // AuctionVerificationRow(data: contentData),
                        // const SizedBox(height: 8),
                        AuctionDetailsGrid(
                          data: contentData,
                          sellerTrailing: (!auction.isOwner && sellerId != null)
                              ? BlocBuilder<FeedBloc, FeedState>(
                                  buildWhen: (p, c) =>
                                      p.followedSellerIds.contains(sellerId) !=
                                          c.followedSellerIds.contains(
                                            sellerId,
                                          ) ||
                                      p.blockedProfileIds.contains(sellerId) !=
                                          c.blockedProfileIds.contains(
                                            sellerId,
                                          ),
                                  builder: (context, feedState) =>
                                      SellerFollowButton(
                                        isFollowing: feedState.followedSellerIds
                                            .contains(sellerId),
                                        isBlocked: feedState.blockedProfileIds
                                            .contains(sellerId),
                                        sellerName: auction.sellerNickname,
                                        onFollow: () => context
                                            .read<FeedBloc>()
                                            .add(FeedFollowRequested(sellerId)),
                                        onUnfollow: () =>
                                            context.read<FeedBloc>().add(
                                              FeedUnfollowRequested(sellerId),
                                            ),
                                      ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 12),
                        AuctionDescriptionSection(
                          text: contentData['description'] as String,
                        ),
                        if (auction.sellerTerms.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _SellerTermsCard(terms: auction.sellerTerms),
                        ],
                        const SizedBox(height: 12),
                        SponsorsSection(sellerId: auction.sellerId),
                        const SizedBox(height: 12),
                        _ItemBidCard(
                          item: item,
                          auction: auction,
                          onBid: canBid
                              ? () => _showBidDialog(context, item, auction)
                              : null,
                          blockedMessage: sellerIsBlocked
                              ? AppLocalizations.of(
                                  context,
                                ).cannotBidSellerBlocked
                              : null,
                        ),
                        // البائع: إنهاء المزاد فوراً وترسية النتائج
                        if (auction.isOwner &&
                            item.status == 'active' &&
                            auctionStarted &&
                            !auctionEnded) ...[
                          const SizedBox(height: 8),
                          _EndAuctionButton(
                            auction: auction,
                            item: item,
                            isClosing: state.isClosing,
                          ),
                        ],
                        // الفائز: متابعة إتمام الشراء (عربون/دفع كامل) في صفحة الفوز
                        if (iAmWinner && winHasFollowUp) ...[
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AuctionWonPage(itemId: item.id),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.emoji_events_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                label: Text(
                                  item.isAwaitingDeposit
                                      ? AppLocalizations.of(context).now4
                                      : item.isReserved
                                      ? AppLocalizations.of(
                                          context,
                                        ).altyrMhjwzLkAkmlAlsdad
                                      : AppLocalizations.of(context).auction29,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.blue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                              ),
                            ),
                          ),
                        ],
                        // البائع: مراجعة إثبات العربون المرسل من الفائز
                        if (auction.isOwner && item.depositProof != null) ...[
                          const SizedBox(height: 8),
                          DepositReviewCard(
                            item: item,
                            onChanged: () => context.read<AuctionsBloc>().add(
                              AuctionItemDetailRequested(
                                itemId: item.id,
                                birdId: item.bird.id,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        if (state.isItemLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        else ...[
                          AuctionBidsSection(
                            bids: state.itemBids,
                            isOwner: auction.isOwner,
                            isSilentHidden:
                                auction.isSilent &&
                                !auction.isOwner &&
                                item.currentPrice == null,
                            auctionEndTime: auction.endTime,
                          ),
                          if (canChallenge) ...[
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: state.isChallengingBidder
                                      ? null
                                      : () => _showChallengePicker(
                                          item.id,
                                          rivalBids,
                                        ),
                                  icon: const Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 18,
                                    color: AppColors.orange,
                                  ),
                                  label: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).challengeBidderButton,
                                    style: const TextStyle(
                                      color: AppColors.orange,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: AppColors.orange,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (canPickRival) ...[
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: state.isPickingRival
                                      ? null
                                      : () => _showRivalPicker(
                                          item.id,
                                          myRivalBids,
                                          item.myRivalPick,
                                        ),
                                  icon: const Icon(
                                    Icons.sports_kabaddi_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  label: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).pickRivalButton,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: AppColors.primary,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (item.hasWinner) ...[
                            const SizedBox(height: 8),
                            _WinnerBar(
                              winnerUsername: item.winnerUsername ?? '',
                              birdName: item.bird.name.isNotEmpty
                                  ? item.bird.name
                                  : auction.title,
                            ),
                          ],
                          // Ratings/reviews are intentionally hidden for now.
                          // const SizedBox(height: 16),
                          // AuctionReviewsSection(reviews: state.itemReviews),
                          // const SizedBox(height: 12),
                          const SizedBox(height: 12),
                          AuctionChatSection(
                            auction: auction,
                            itemId: item.id,
                            socketService: _itemSocket,
                          ),
                        ],
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _buildBirdInfoData(AuctionBirdModel bird) {
    return {
      'name': bird.name.isNotEmpty
          ? bird.name
          : AppLocalizations.of(context).pairedBird,
      'breed': bird.colour.isNotEmpty
          ? bird.colour
          : bird.breed.isNotEmpty
          ? bird.breed
          : '—',
      'isLimited': widget.auction.isActive && !widget.auction.isEnded,
      'approximatePrice': bird.approximatePrice != null
          ? context.dualPriceString(
              double.tryParse(bird.approximatePrice!) ?? 0,
              widget.auction.currency,
            )
          : null,
      'ageLabel': bird.ageLabel,
      'fatherLabel': bird.father?.label,
      'motherLabel': bird.mother?.label,
    };
  }
}

// ── Rival picker sheet: choose a rival, or see who's currently picked ────────
// ── Persistent "you've been challenged" banner ────────────────────────────────
// Anonymous by design — mirrors the notification: the target learns THAT
// they were challenged, never by whom (see BidderChallengeService._notify).
class _ChallengeReceivedBanner extends StatelessWidget {
  final int count;

  const _ChallengeReceivedBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            color: AppColors.error,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l.challengeReceivedBanner,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.error,
              ),
            ),
          ),
          if (count > 1) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RivalPickerSheet extends StatelessWidget {
  final int itemId;
  final List<BidModel> rivals;
  final RivalPickModel? initialPick;

  const _RivalPickerSheet({
    required this.itemId,
    required this.rivals,
    required this.initialPick,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: DefaultTabController(
        length: 2,
        initialIndex: initialPick != null ? 1 : 0,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  l.pickRivalTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TabBar(
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                tabs: [
                  Tab(text: l.pickRivalChooseTab),
                  Tab(text: l.pickRivalMyPickTab),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _RivalChooseTab(itemId: itemId, rivals: rivals),
                    _RivalMyPickTab(pick: initialPick),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RivalChooseTab extends StatelessWidget {
  final int itemId;
  final List<BidModel> rivals;

  const _RivalChooseTab({required this.itemId, required this.rivals});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (rivals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l.pickRivalNoRivals,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }
    final bloc = context.read<AuctionsBloc>();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            l.pickRivalPrompt,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        ...rivals.map(
          (bid) => ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.primaryLight,
              child: Icon(
                Icons.sports_kabaddi_rounded,
                color: AppColors.primary,
              ),
            ),
            title: Text(bid.bidderUsername ?? ''),
            onTap: () {
              Navigator.of(context).pop();
              bloc.add(
                AuctionRivalPicked(
                  itemId: itemId,
                  targetBidId: bid.id,
                  rivalUsername: bid.bidderUsername,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _RivalMyPickTab extends StatelessWidget {
  final RivalPickModel? pick;

  const _RivalMyPickTab({required this.pick});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final currentPick = pick;
    if (currentPick == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l.pickRivalNonePickedYet,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: AppColors.primaryLight,
              child: Icon(
                Icons.sports_kabaddi_rounded,
                color: AppColors.primary,
              ),
            ),
            title: Text(
              l.pickRivalCurrentLabel(currentPick.rivalUsername ?? l.unknown),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.pickRivalChangeHint,
            style: const TextStyle(fontSize: 12, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

// ── Current bid / price card ──────────────────────────────────────────────────
class _ItemBidCard extends StatelessWidget {
  final AuctionItemModel item;
  final AuctionModel auction;
  final VoidCallback? onBid;
  final String? blockedMessage;

  const _ItemBidCard({
    required this.item,
    required this.auction,
    this.onBid,
    this.blockedMessage,
  });

  @override
  Widget build(BuildContext context) {
    final minBid = item.minNextBid(
      isSilent: auction.isSilent,
      minBidIncrement: auction.minBidIncrement,
    );
    final now = DateTime.now();
    final isUpcoming = now.isBefore(auction.startTime);
    final isEnded = now.isAfter(auction.endTime);
    // The backend only ever nulls `current_price` for a silent, non-owner
    // viewer who isn't this item's settled winner — open auctions never send
    // a null price. Gating on that (rather than item.status) keeps this in
    // sync once the item settles, instead of unmasking for every non-winner.
    final isSilentHidden =
        auction.isSilent && !auction.isOwner && item.currentPrice == null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.trending_up_rounded,
                          size: 20,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isSilentHidden
                                  ? AppLocalizations.of(
                                      context,
                                    ).silentPriceHiddenLabel
                                  : AppLocalizations.of(context).currentPrice,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (!isSilentHidden && item.bids.isNotEmpty)
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).bidCountLabel(item.bids.length),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textHint,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (auction.isSilent)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.textPrimary.withValues(
                                alpha: 0.08,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              AppLocalizations.of(context).silentAuctionBadge,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      _StatusBadge(
                        item: item,
                        isUpcoming: isUpcoming,
                        isEnded: isEnded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (isSilentHidden)
                    Text(
                      item.myBidAmount != null
                          ? '${AppLocalizations.of(context).yourOfferLabel}: '
                                '${context.ownerAwarePriceString(item.myBidAmount!, item.currency, isOwner: false)}'
                          : AppLocalizations.of(
                              context,
                            ).silentNoOfferYetMessage,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    )
                  else
                    OwnerAwarePriceText(
                      item.currentPrice!,
                      item.currency,
                      isOwner: auction.isOwner,
                      style: const TextStyle(
                        fontSize: 26,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                      approxStyle: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _PriceDetailTile(
                          label: AppLocalizations.of(context).minimumBid2,
                          amount: minBid,
                          currency: item.currency,
                          isOwner: auction.isOwner,
                          icon: Icons.gavel_rounded,
                          emphasized: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _PriceDetailTile(
                          label: AppLocalizations.of(
                            context,
                          ).startingPriceLabel,
                          amount: item.startingPrice,
                          currency: item.currency,
                          isOwner: auction.isOwner,
                          icon: Icons.flag_outlined,
                        ),
                      ),
                    ],
                  ),
                  if (auction.isSilent &&
                      auction.isOwner &&
                      item.silentReservePrice != null) ...[
                    const SizedBox(height: 10),
                    _PriceDetailTile(
                      label: AppLocalizations.of(
                        context,
                      ).silentReservePriceField,
                      amount: item.silentReservePrice!,
                      currency: item.currency,
                      isOwner: auction.isOwner,
                      icon: Icons.lock_outline_rounded,
                    ),
                  ],
                  if (item.myBidAmount != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.blueLight.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 18,
                            color: AppColors.blue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).myBidDisplay(
                                context.ownerAwarePriceString(
                                  item.myBidAmount!,
                                  item.currency,
                                  isOwner: auction.isOwner,
                                ),
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            if (onBid != null)
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    if (onBid != null) ...[
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: onBid,
                          icon: const Icon(
                            Icons.gavel_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          label: Text(
                            AppLocalizations.of(context).bidNowBtn,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else if (blockedMessage == null && !auction.isOwner && isUpcoming)
              Padding(
                padding: const EdgeInsets.all(14),
                child: _UpcomingPlaceholder(startTime: auction.startTime),
              )
            else
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  blockedMessage ??
                      (auction.isOwner
                          ? AppLocalizations.of(context).no3
                          : AppLocalizations.of(context).auctionEnded2),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Compact secondary price cell ────────────────────────────────────────────
class _PriceDetailTile extends StatelessWidget {
  final String label;
  final num amount;
  final String currency;
  final bool isOwner;
  final IconData icon;
  final bool emphasized;

  const _PriceDetailTile({
    required this.label,
    required this.amount,
    required this.currency,
    required this.isOwner,
    required this.icon,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = emphasized
        ? AppColors.primaryDark
        : AppColors.textPrimary;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: emphasized ? AppColors.primaryLight : AppColors.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: emphasized
              ? AppColors.primary.withValues(alpha: 0.22)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 15,
                color: emphasized ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: emphasized
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          OwnerAwarePriceText(
            amount,
            currency,
            isOwner: isOwner,
            style: TextStyle(
              fontSize: 14,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
            approxStyle: TextStyle(
              fontSize: 10,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: emphasized
                  ? AppColors.primaryDark
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Seller: end the auction immediately ──────────────────────────────────────
class _EndAuctionButton extends StatelessWidget {
  final AuctionModel auction;
  final AuctionItemModel item;
  final bool isClosing;

  const _EndAuctionButton({
    required this.auction,
    required this.item,
    required this.isClosing,
  });

  Future<void> _confirm(BuildContext context) async {
    final bloc = context.read<AuctionsBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).migratedText025),
        content: Text(
          auction.items.length > 1
              ? localizedText(
                  ar: 'سيتم إنهاء المزاد فوراً وترسية جميع الطيور (${auction.items.length}) على أعلى مزايد لكل منها. الطيور بدون مزايدات ستُعتبر غير مباعة. هل أنت متأكد؟',
                  en: 'The auction will end immediately and all birds (${auction.items.length}) will be awarded to the highest bidder for each. Birds without bids will be considered unsold. Are you sure?',
                )
              : AppLocalizations.of(context).migratedText026,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(context).back),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(
              AppLocalizations.of(context).migratedText027,
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      bloc.add(
        AuctionCloseRequested(
          auction.id,
          itemId: item.id,
          birdId: item.bird.id,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: OutlinedButton.icon(
          onPressed: isClosing ? null : () => _confirm(context),
          icon: isClosing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.error,
                  ),
                )
              : const Icon(
                  Icons.stop_circle_outlined,
                  color: AppColors.error,
                  size: 20,
                ),
          label: Text(
            l.migratedText025,
            style: TextStyle(
              color: AppColors.error,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.error),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Upcoming-auction placeholder (start_time still in the future) ────────────
class _UpcomingPlaceholder extends StatelessWidget {
  final DateTime startTime;
  const _UpcomingPlaceholder({required this.startTime});

  String _countdown(BuildContext context) {
    final l = AppLocalizations.of(context);
    final diff = startTime.difference(DateTime.now());
    if (diff.isNegative) return l.auctionStartsInMoments;
    if (diff.inDays > 0) return l.auctionStartsInDays(diff.inDays);
    if (diff.inHours > 0) return l.auctionStartsInHours(diff.inHours);
    if (diff.inMinutes > 0) return l.auctionStartsInMinutes(diff.inMinutes);
    return l.auctionStartsInMoments;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          const Icon(Icons.schedule_rounded, color: AppColors.blue, size: 26),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).auctionNotStarted,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.blue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _countdown(context),
            style: const TextStyle(fontSize: 12, color: AppColors.blue),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final AuctionItemModel item;
  final bool isUpcoming;
  final bool isEnded;
  const _StatusBadge({
    required this.item,
    required this.isUpcoming,
    required this.isEnded,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    if (item.status == 'sold') {
      color = AppColors.orange;
      label = AppLocalizations.of(context).sold;
    } else if (item.status == 'unsold' || item.status == 'cancelled') {
      color = AppColors.textSecondary;
      label = AppLocalizations.of(context).sold2;
    } else if (isUpcoming) {
      color = AppColors.blue;
      label = AppLocalizations.of(context).upcoming;
    } else if (isEnded) {
      color = AppColors.textSecondary;
      label = AppLocalizations.of(context).expired2;
    } else {
      color = AppColors.primary;
      label = AppLocalizations.of(context).active;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

// ── Winner bar ────────────────────────────────────────────────────────────────
class _WinnerBar extends StatelessWidget {
  final String winnerUsername;
  final String birdName;
  const _WinnerBar({required this.winnerUsername, required this.birdName});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
          begin: AlignmentDirectional.centerEnd,
          end: AlignmentDirectional.centerStart,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        winnerUsername,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text('🎉', style: TextStyle(fontSize: 14)),
                  ],
                ),
                Text(
                  AppLocalizations.of(context).wonAuctionBird(birdName),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bid bottom sheet ──────────────────────────────────────────────────────────
class _BidSheet extends StatefulWidget {
  final AuctionItemModel item;
  final AuctionModel auction;
  final double minBid;

  const _BidSheet({
    required this.item,
    required this.auction,
    required this.minBid,
  });

  @override
  State<_BidSheet> createState() => _BidSheetState();
}

class _BidSheetState extends State<_BidSheet> with WidgetsBindingObserver {
  late final TextEditingController _ctrl;
  final _scrollCtrl = ScrollController();
  String? _validationError;

  /// Per-bid payment-mode choice. Only relevant (and required) when the
  /// auction is conditional — null forces the user to pick before they can
  /// submit, matching "the user must select one of them to bid."
  String? _bidMode;

  bool get _needsModeChoice => widget.item.isConditional;
  bool get _canSubmit =>
      _validationError == null && (!_needsModeChoice || _bidMode != null);

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.minBid.toStringAsFixed(0));
    _ctrl.addListener(_validate);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollCtrl.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  /// The amount field autofocuses on open, so the keyboard starts animating
  /// in before Flutter's default "scroll the focused field into view" logic
  /// knows the keyboard's final height — it fires too early and the field
  /// (plus the submit button below it) ends up hidden behind the keyboard.
  /// Once the keyboard has actually finished resizing the viewport, scroll
  /// the sheet to its bottom so the field and the submit button both clear
  /// the keyboard together.
  @override
  void didChangeMetrics() {
    final bottomInset = View.of(context).viewInsets.bottom;
    if (bottomInset <= 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  void _validate() {
    final v = double.tryParse(_ctrl.text.trim());
    setState(() {
      if (v == null) {
        _validationError = AppLocalizations.of(context).enterValidNumber2;
      } else if (v < widget.minBid) {
        _validationError = AppLocalizations.of(context).minimumBid(
          context.ownerAwarePriceString(
            widget.minBid,
            widget.item.currency,
            isOwner: false,
          ),
        );
      } else {
        _validationError = null;
      }
    });
  }

  void _setAmount(double amount) {
    _ctrl.text = amount.toStringAsFixed(0);
    _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
    _validate();
  }

  void _submit(BuildContext ctx) {
    final amount = double.tryParse(_ctrl.text.trim()) ?? 0;
    if (amount < widget.minBid) return;
    if (_needsModeChoice && _bidMode == null) return;
    ctx.read<AuctionsBloc>().add(
      AuctionBidPlaced(
        itemId: widget.item.id,
        amount: amount,
        bidMode: _needsModeChoice ? _bidMode : null,
      ),
    );
    Navigator.pop(ctx);
  }

  @override
  Widget build(BuildContext context) {
    final inc = widget.auction.minBidIncrement;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    // The amount typed into the field below is always in the listing's own
    // (native) currency — that's what actually gets submitted as the bid —
    // so the prefix must label it with the native symbol, never the
    // viewer's own profile currency, or the number and its label would
    // silently disagree.
    final currencySymbol = isArabic
        ? CurrencyCatalog.of(widget.item.currency).symbolAr
        : CurrencyCatalog.of(widget.item.currency).symbolEn;
    final chips = [
      (AppLocalizations.of(context).minimumBid2, widget.minBid),
      (
        '+${context.ownerAwarePriceString(inc * 2, widget.item.currency, isOwner: false)}',
        widget.minBid + inc,
      ),
      (
        '+${context.ownerAwarePriceString(inc * 5, widget.item.currency, isOwner: false)}',
        widget.minBid + inc * 4,
      ),
      (
        '+${context.ownerAwarePriceString(inc * 10, widget.item.currency, isOwner: false)}',
        widget.minBid + inc * 9,
      ),
    ];

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            controller: _scrollCtrl,
            // Ensures the amount field auto-scrolls above the keyboard
            // instead of being hidden behind it once the sheet + keyboard
            // no longer both fit on screen (e.g. conditional-auction mode
            // selector pushes total content past the visible height).
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                if (widget.auction.isSilent)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      AppLocalizations.of(context).silentEqualBidRule,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.gavel_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context).placeBidTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            widget.item.bird.name.isNotEmpty
                                ? widget.item.bird.name
                                : widget.auction.title,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pageBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        _PricePill(
                          label:
                              widget.auction.isSilent && !widget.auction.isOwner
                              ? AppLocalizations.of(
                                  context,
                                ).silentPriceHiddenLabel
                              : AppLocalizations.of(context).currentPrice2,
                          value:
                              widget.auction.isSilent && !widget.auction.isOwner
                              ? (widget.item.myBidAmount != null
                                    ? context.ownerAwarePriceString(
                                        widget.item.myBidAmount!,
                                        widget.item.currency,
                                        isOwner: false,
                                      )
                                    : '—')
                              : context.ownerAwarePriceString(
                                  widget.item.currentPrice!,
                                  widget.item.currency,
                                  isOwner: false,
                                ),
                          valueColor: AppColors.textPrimary,
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: AppColors.divider,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        _PricePill(
                          label: AppLocalizations.of(context).minimumBid3,
                          value: context.ownerAwarePriceString(
                            widget.minBid,
                            widget.item.currency,
                            isOwner: false,
                          ),
                          valueColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_needsModeChoice) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _BidModeSelector(
                      item: widget.item,
                      value: _bidMode,
                      onChanged: (mode) => setState(() => _bidMode = mode),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: chips.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final (label, amount) = chips[i];
                      final current = double.tryParse(_ctrl.text.trim()) ?? -1;
                      final selected = (current - amount).abs() < 0.01;
                      return GestureDetector(
                        onTap: () => _setAmount(amount),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _ctrl,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.start,
                    decoration: InputDecoration(
                      prefixText: currencySymbol,
                      prefixStyle: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      hintText: '0',
                      errorText: _validationError,
                      filled: true,
                      fillColor: AppColors.pageBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.error,
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: BlocBuilder<AuctionsBloc, AuctionsState>(
                    builder: (blocCtx, state) => Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              AppLocalizations.of(context).cancel,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 5,
                          child: ElevatedButton(
                            onPressed: (state.isBidding || !_canSubmit)
                                ? null
                                : () => _submit(blocCtx),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              disabledBackgroundColor: AppColors.primary
                                  .withValues(alpha: 0.4),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: state.isBidding
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.gavel_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        AppLocalizations.of(context).bidNowBtn,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown only on conditional-enabled auctions. The bidder must pick, for
/// THIS bid, whether it's a normal bid (48h full payment if it wins) or a
/// conditional bid (deposit within 60 minutes after winning, then the balance
/// within the seller's fixed tier). No payment is taken while bidding. Every
/// bid choice is independent — picking one mode
/// here doesn't lock in future bids on the same item.
class _BidModeSelector extends StatelessWidget {
  final AuctionItemModel item;
  final String? value;
  final ValueChanged<String> onChanged;

  const _BidModeSelector({
    required this.item,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tier = item.auctionDepositTiers.isNotEmpty
        ? item.auctionDepositTiers.first
        : null;
    final conditionalSubtitle = tier != null
        ? AppLocalizations.of(context).no63(tier.percent, tier.days)
        : AppLocalizations.of(context).no64;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).migratedText028,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        _BidModeOption(
          title: AppLocalizations.of(context).mzaydaAadya,
          subtitle: AppLocalizations.of(context).no65,
          selected: value == BidMode.instant,
          onTap: () => onChanged(BidMode.instant),
        ),
        const SizedBox(height: 8),
        _BidModeOption(
          title: AppLocalizations.of(context).mzaydaMshrwtaBarbwn,
          subtitle: conditionalSubtitle,
          selected: value == BidMode.conditional,
          onTap: () => onChanged(BidMode.conditional),
        ),
      ],
    );
  }
}

class _BidModeOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _BidModeOption({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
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

// ── Paired bird card (pair auctions) ─────────────────────────────────────────
class _PairedBirdCard extends StatefulWidget {
  final AuctionBirdModel bird;
  final Map<String, dynamic> data;

  const _PairedBirdCard({required this.bird, required this.data});

  @override
  State<_PairedBirdCard> createState() => _PairedBirdCardState();
}

class _PairedBirdCardState extends State<_PairedBirdCard> {
  int _currentImage = 0;
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bird = widget.bird;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  size: 16,
                  color: AppColors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  l.pairedBird,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.orange,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(0),
            ),
            child: AuctionMediaSection(
              currentImage: _currentImage,
              isFavorite: _isFavorite,
              onPageChanged: (i) => setState(() => _currentImage = i),
              onFavorite: () => setState(() => _isFavorite = !_isFavorite),
              imageUrls: bird.mediaUrls,
              videoUrl: bird.videoUrl,
            ),
          ),
          AuctionBirdInfoSection(data: widget.data),
          const Divider(height: 1, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              children: [
                _InfoRow(
                  label: l.ringNumber,
                  value: bird.ringNumber.isNotEmpty ? bird.ringNumber : '—',
                ),
                _InfoRow(
                  label: l.gender,
                  value: bird.gender == 'female' ? l.female : l.male,
                ),
                if (bird.colour.isNotEmpty)
                  _InfoRow(label: l.birdColour, value: bird.colour),
                if (bird.breed.isNotEmpty)
                  _InfoRow(label: l.breed, value: bird.breed),
                if (bird.notes.isNotEmpty)
                  _InfoRow(label: l.notesTitle, value: bird.notes),
                if (bird.ageLabel != null)
                  _InfoRow(
                    label: l.pedigreeBirthdayLabel,
                    value: bird.ageLabel!,
                  ),
                if (bird.father != null)
                  _InfoRow(
                    label: l.pedigreeFatherLabel,
                    value: bird.father!.label,
                  ),
                if (bird.mother != null)
                  _InfoRow(
                    label: l.pedigreeMotherLabel,
                    value: bird.mother!.label,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PricePill extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  const _PricePill({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Admin Target banner (spec §3.4 مستهدف الإدارة) ────────────────────────────
class _AuctionTargetBadge extends StatelessWidget {
  final AuctionModel auction;
  const _AuctionTargetBadge({required this.auction});

  String? _prizeTypeLabel(AppLocalizations l) {
    switch (auction.targetPrizeType) {
      case 'badge':
        return l.auctionTargetPrizeTypeBadge;
      case 'discount':
        return l.auctionTargetPrizeTypeDiscount;
      case 'amount':
        return l.auctionTargetPrizeTypeAmount;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final reached = auction.targetReachedAt != null;
    final color = reached ? AppColors.success : AppColors.primary;
    final prizeTypeLabel = _prizeTypeLabel(l);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                reached ? Icons.emoji_events_rounded : Icons.flag_rounded,
                color: color,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reached ? l.auctionTargetReachedLabel : l.auctionTargetLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              if (!reached && auction.targetAmount != null)
                OwnerAwarePriceText(
                  auction.targetAmount!,
                  auction.currency,
                  isOwner: auction.isOwner,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
            ],
          ),
          if (prizeTypeLabel != null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 24),
              child: Text(
                l.auctionTargetPrizeInfo(prizeTypeLabel),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color.withValues(alpha: 0.85),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Auction summary card (single-bird shortcut) ───────────────────────────────
class _AuctionSummaryStrip extends StatefulWidget {
  final AuctionModel auction;
  const _AuctionSummaryStrip({required this.auction});

  @override
  State<_AuctionSummaryStrip> createState() => _AuctionSummaryStripState();
}

class _AuctionSummaryStripState extends State<_AuctionSummaryStrip> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _timeRemaining(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final auction = widget.auction;
    if (auction.status == 'cancelled' || auction.status == 'closed') {
      return localizedAuctionStatus(auction.status, l);
    }
    if (auction.isEnded || auction.endTime.isBefore(now)) return l.auctionEnded;
    final diff = auction.endTime.difference(now);
    if (diff.inDays > 0) return l.daysRemaining(diff.inDays);
    if (diff.inHours > 0) return l.hoursRemaining(diff.inHours);
    if (diff.inMinutes > 0) return l.minutesRemaining(diff.inMinutes);
    return l.endingSoon;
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
    final endDate = context.localDateTimeString(
      auction.endTime,
      showTime: false,
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    auction.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StripBadge(
                  label: localizedAuctionType(auction.auctionType, l),
                  color: AppColors.blue,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _StripBadge(
                  label: localizedAuctionStatus(auction.status, l),
                  color: statusColor,
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.person_outline,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    auction.sellerNickname.isNotEmpty
                        ? auction.sellerNickname
                        : '—',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _StripChip(
                  icon: Icons.access_time_rounded,
                  label: _timeRemaining(context),
                  color: auction.isActive
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                _StripChip(
                  icon: Icons.calendar_today_rounded,
                  label: endDate,
                  color: AppColors.textSecondary,
                ),
                _StripChip(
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StripBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StripBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
    ),
  );
}

class _StripChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _StripChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: color),
      const SizedBox(width: 4),
      Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}

// ── Race history card (racing auctions only, req #3) ────────────────────────────
class _RaceHistoryCard extends StatelessWidget {
  const _RaceHistoryCard({
    required this.results,
    required this.loading,
    this.sellerRecords = const [],
  });

  final List<RaceResultModel> results;
  final bool loading;
  final List<AuctionBirdRaceRecordModel> sellerRecords;

  @override
  Widget build(BuildContext context) {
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
          // Official race-results placeholder (apps.races lookup by ring
          // number) — commented out for now, seller-entered records only.
          // const Text(
          //   'نتائج السباقات الرسمية',
          //   style: TextStyle(
          //     fontSize: 14,
          //     fontWeight: FontWeight.bold,
          //     color: AppColors.textPrimary,
          //   ),
          // ),
          // const SizedBox(height: 12),
          // if (loading)
          //   const Center(
          //     child: Padding(
          //       padding: EdgeInsets.all(12),
          //       child: CircularProgressIndicator(strokeWidth: 2),
          //     ),
          //   )
          // else if (results.isEmpty)
          //   const Text(
          //     'لا يوجد سجل سباقات رسمي لهذا الطائر',
          //     style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          //   )
          // else
          //   RaceResultsTable(results: results),
          if (sellerRecords.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).migratedText029,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...sellerRecords.map(
              (r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${r.rank}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        r.distanceKm != null
                            ? AppLocalizations.of(context).km2(
                                '${r.raceName} — ${r.raceDate.year}-${r.raceDate.month.toString().padLeft(2, '0')}-${r.raceDate.day.toString().padLeft(2, '0')}',
                                r.distanceKm!,
                              )
                            : '${r.raceName} — ${r.raceDate.year}-${r.raceDate.month.toString().padLeft(2, '0')}-${r.raceDate.day.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
          ...terms.map(
            (term) => Padding(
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
            ),
          ),
        ],
      ),
    );
  }
}
