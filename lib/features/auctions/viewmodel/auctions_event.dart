part of 'auctions_bloc.dart';

abstract class AuctionsEvent extends Equatable {
  const AuctionsEvent();

  @override
  List<Object?> get props => [];
}

class AuctionsStarted extends AuctionsEvent {
  const AuctionsStarted();
}

class AuctionsRefreshRequested extends AuctionsEvent {
  const AuctionsRefreshRequested();
}

/// Loads the "ending soon" section from the dedicated backend endpoint
/// (`GET /auctions/ending_soon/?minutes=`) instead of client-side filtering
/// the already-loaded active list. Public/un-scoped on the backend, so this
/// is only used for the customer-facing browse view — sellers' "My
/// Auctions" ending-soon section stays derived from their own owner-scoped
/// list, since this endpoint has no owner filter.
class AuctionsEndingSoonRequested extends AuctionsEvent {
  final int minutes;
  const AuctionsEndingSoonRequested({this.minutes = 180});

  @override
  List<Object?> get props => [minutes];
}

/// Fired every 5s while the auctions list is on screen — silently refreshes
/// prices/highest-bid for the currently loaded auctions so users always bid
/// against the live highest price.
class AuctionsPricesPollTick extends AuctionsEvent {
  const AuctionsPricesPollTick();
}

class AuctionsLoadMoreRequested extends AuctionsEvent {
  const AuctionsLoadMoreRequested();
}

class AuctionsFilterChanged extends AuctionsEvent {
  // 'all' | 'my_auctions' | 'my_active' | 'my_ended' | 'my_cancelled'
  final String filter;
  const AuctionsFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}

class AuctionDetailRequested extends AuctionsEvent {
  final int auctionId;
  const AuctionDetailRequested(this.auctionId);

  @override
  List<Object?> get props => [auctionId];
}

/// Fired periodically while the overview page is on screen — re-fetches just
/// the auction (end_time/status/current prices) without touching
/// [AuctionsState.status], so an auto-extended deadline or a seller closing
/// the auction reaches an already-open page without flashing a loading
/// spinner over the whole body.
class AuctionDetailSilentRefresh extends AuctionsEvent {
  final int auctionId;
  const AuctionDetailSilentRefresh(this.auctionId);

  @override
  List<Object?> get props => [auctionId];
}

class AuctionBidPlaced extends AuctionsEvent {
  final int itemId;
  final double amount;

  /// Required only when the auction is conditional — the bidder's per-bid
  /// choice of payment mode (BidMode.instant / BidMode.conditional). Null
  /// for non-conditional auctions, where there's nothing to choose.
  final String? bidMode;

  const AuctionBidPlaced({
    required this.itemId,
    required this.amount,
    this.bidMode,
  });

  @override
  List<Object?> get props => [itemId, amount, bidMode];
}

class AuctionSellerBirdsRequested extends AuctionsEvent {
  final bool mineOnly;
  final bool availableForAuction;
  const AuctionSellerBirdsRequested({
    this.mineOnly = false,
    this.availableForAuction = false,
  });

  @override
  List<Object?> get props => [mineOnly, availableForAuction];
}

class AuctionAvailableBirdIdsRequested extends AuctionsEvent {
  const AuctionAvailableBirdIdsRequested();
}

class AuctionCreateRequested extends AuctionsEvent {
  final AuctionCreatePayload payload;
  /// Auction-bird IDs created by the current form submission. They are
  /// deleted if auction creation fails; pre-existing seller birds are never
  /// included here.
  final Set<int> rollbackBirdIds;

  const AuctionCreateRequested(
    this.payload, {
    this.rollbackBirdIds = const <int>{},
  });

  @override
  List<Object?> get props => [payload, rollbackBirdIds];
}

class AuctionItemDetailRequested extends AuctionsEvent {
  final int itemId;
  final int birdId;
  const AuctionItemDetailRequested({required this.itemId, required this.birdId});

  @override
  List<Object?> get props => [itemId, birdId];
}

class AuctionBidderChallengeSent extends AuctionsEvent {
  final int itemId;
  final int targetBidId;
  const AuctionBidderChallengeSent({
    required this.itemId,
    required this.targetBidId,
  });

  @override
  List<Object?> get props => [itemId, targetBidId];
}

class AuctionRivalPicked extends AuctionsEvent {
  final int itemId;
  final int targetBidId;

  /// The picked rival's username, already visible to the caller from the
  /// candidate list they tapped — used to optimistically show "your
  /// current rival" immediately, without waiting on a follow-up refetch.
  final String? rivalUsername;

  const AuctionRivalPicked({
    required this.itemId,
    required this.targetBidId,
    this.rivalUsername,
  });

  @override
  List<Object?> get props => [itemId, targetBidId, rivalUsername];
}

class AuctionItemFavoriteToggled extends AuctionsEvent {
  final int itemId;
  final bool currentlyFavorited;
  const AuctionItemFavoriteToggled({
    required this.itemId,
    required this.currentlyFavorited,
  });

  @override
  List<Object?> get props => [itemId, currentlyFavorited];
}

/// Fired every 5s while an item detail page is on screen — silently
/// refreshes the bidders list (and current price) without touching
/// [AuctionsState.isItemLoading], so the bidders section updates in place
/// instead of flashing a loading spinner.
class AuctionItemBidsPollTick extends AuctionsEvent {
  final int itemId;

  /// When provided, also re-fetches the parent auction so an auto-extended
  /// [AuctionModel.endTime] (or a status flip to ended) reaches screens that
  /// have been open since before the extension happened — otherwise their
  /// countdown keeps ticking against the stale cached end time.
  final int? auctionId;
  const AuctionItemBidsPollTick(this.itemId, {this.auctionId});

  @override
  List<Object?> get props => [itemId, auctionId];
}

class AuctionCancelRequested extends AuctionsEvent {
  final int auctionId;
  const AuctionCancelRequested(this.auctionId);

  @override
  List<Object?> get props => [auctionId];
}

/// Seller ends their auction immediately — winners are settled right away.
/// [itemId]/[birdId] refresh the item detail in place after closing.
class AuctionCloseRequested extends AuctionsEvent {
  final int auctionId;
  final int? itemId;
  final int? birdId;
  const AuctionCloseRequested(this.auctionId, {this.itemId, this.birdId});

  @override
  List<Object?> get props => [auctionId, itemId, birdId];
}

/// Seller (owner) or manager confirms a raffle prize was honored manually
/// — only meaningful for `free_shipping`, which has no automated delivery.
class AuctionRaffleFulfillRequested extends AuctionsEvent {
  final int auctionId;
  const AuctionRaffleFulfillRequested(this.auctionId);

  @override
  List<Object?> get props => [auctionId];
}

class AuctionUpdateRequested extends AuctionsEvent {
  final int auctionId;
  final String? title;
  final String? description;
  final String? tags;
  final DateTime? startTime;
  final DateTime? endTime;
  const AuctionUpdateRequested({
    required this.auctionId,
    this.title,
    this.description,
    this.tags,
    this.startTime,
    this.endTime,
  });

  @override
  List<Object?> get props => [auctionId, title, description, tags, startTime, endTime];
}

class AuctionReactivateRequested extends AuctionsEvent {
  final int auctionId;
  final DateTime startTime;
  final DateTime endTime;
  const AuctionReactivateRequested({
    required this.auctionId,
    required this.startTime,
    required this.endTime,
  });

  @override
  List<Object?> get props => [auctionId, startTime, endTime];
}

class AuctionDeleteRequested extends AuctionsEvent {
  final int auctionId;
  const AuctionDeleteRequested(this.auctionId);

  @override
  List<Object?> get props => [auctionId];
}

class AuctionMyBidsLoadRequested extends AuctionsEvent {
  const AuctionMyBidsLoadRequested();
}

class AuctionMyBidsLoadMoreRequested extends AuctionsEvent {
  const AuctionMyBidsLoadMoreRequested();
}

class AuctionBirdCreateRequested extends AuctionsEvent {
  final Map<String, dynamic> data;
  const AuctionBirdCreateRequested(this.data);

  @override
  List<Object?> get props => [data];
}

class AuctionBirdsRequested extends AuctionsEvent {
  const AuctionBirdsRequested();
}

class AuctionBirdUpdateRequested extends AuctionsEvent {
  final int id;
  final Map<String, dynamic> data;
  const AuctionBirdUpdateRequested({required this.id, required this.data});

  @override
  List<Object?> get props => [id, data];
}

class AuctionBirdDeleteRequested extends AuctionsEvent {
  final int id;
  const AuctionBirdDeleteRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class SellerTermsRequested extends AuctionsEvent {
  const SellerTermsRequested();
}

class SellerTermCreateRequested extends AuctionsEvent {
  final String title;
  final String body;
  const SellerTermCreateRequested({required this.title, required this.body});

  @override
  List<Object?> get props => [title, body];
}

class SellerTermUpdateRequested extends AuctionsEvent {
  final int id;
  final String title;
  final String body;
  const SellerTermUpdateRequested({required this.id, required this.title, required this.body});

  @override
  List<Object?> get props => [id, title, body];
}

class SellerTermDeleteRequested extends AuctionsEvent {
  final int id;
  const SellerTermDeleteRequested(this.id);

  @override
  List<Object?> get props => [id];
}
