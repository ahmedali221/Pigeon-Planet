part of 'auctions_bloc.dart';

enum AuctionsStatus { initial, loading, loaded, detail, error }

class AuctionsState extends Equatable {
  final AuctionsStatus status;
  final List<AuctionModel> auctions;
  final List<AuctionModel> endingSoonAuctions;
  final bool auctionsHasMore;
  final int auctionsCurrentPage;
  final bool auctionsLoadingMore;
  final AuctionModel? selectedAuction;
  final List<BidModel> bids;
  final List<AssetRatingModel> reviews;
  // Per selected item (loaded when user opens an item detail)
  final AuctionItemModel? selectedItemDetail;
  final List<BidModel> itemBids;
  final List<AssetRatingModel> itemReviews;
  final bool isItemLoading;
  final String activeFilter;
  final String? errorMessage;
  final bool isBidding;
  final bool isChallengingBidder;
  final String? challengeError;
  final int challengeSentTick;
  final bool isPickingRival;
  final String? pickRivalError;
  final int rivalPickedTick;
  final List<BirdSummaryModel> sellerBirds;
  final bool sellerBirdsLoading;
  final bool isCreating;
  final String? createError;
  final AuctionModel? createdAuction;
  // null = not yet fetched; empty set = all birds are in auctions
  final Set<int>? availableForAuctionBirdIds;
  final bool isCancelling;
  final String? cancelError;
  final bool isClosing;
  final String? closeError;
  /// Set once after a successful seller "end auction now" — the page
  /// listener uses this single transition to show the success snackbar.
  final bool closeSucceeded;
  final bool isFulfillingRaffle;
  final String? fulfillRaffleError;
  final AuctionRaffleWinModel? fulfilledRaffleWin;
  final bool isUpdating;
  final String? updateError;
  final bool isDeleting;
  final String? deleteError;
  final bool isReactivating;
  final String? reactivateError;
  final List<BidModel> myBids;
  final bool myBidsLoading;
  final bool myBidsLoadingMore;
  final bool myBidsHasMore;
  final int myBidsCurrentPage;
  // ── Auction Birds ─────────────────────────────────────────────────────────
  final List<AuctionBirdModel> auctionBirds;
  final bool auctionBirdsLoading;
  final bool isCreatingBird;
  final AuctionBirdModel? createdBird;
  final String? birdCreateError;
  final bool isManagingBird;
  final String? birdManageError;
  // ── Seller Terms ──────────────────────────────────────────────────────────
  final List<SellerTermModel> sellerTerms;
  final bool sellerTermsLoading;
  final bool isManagingTerm;
  final String? termError;
  // ── Racing auctions: previous results per bird ring number ──────────────────
  final Map<String, List<RaceResultModel>> raceHistoryByRingNumber;
  final bool isLoadingRaceHistory;

  const AuctionsState({
    this.status = AuctionsStatus.initial,
    this.auctions = const [],
    this.endingSoonAuctions = const [],
    this.auctionsHasMore = false,
    this.auctionsCurrentPage = 1,
    this.auctionsLoadingMore = false,
    this.selectedAuction,
    this.bids = const [],
    this.reviews = const [],
    this.selectedItemDetail,
    this.itemBids = const [],
    this.itemReviews = const [],
    this.isItemLoading = false,
    this.activeFilter = 'all',
    this.errorMessage,
    this.isBidding = false,
    this.isChallengingBidder = false,
    this.challengeError,
    this.challengeSentTick = 0,
    this.isPickingRival = false,
    this.pickRivalError,
    this.rivalPickedTick = 0,
    this.sellerBirds = const [],
    this.sellerBirdsLoading = false,
    this.isCreating = false,
    this.createError,
    this.createdAuction,
    this.availableForAuctionBirdIds,
    this.isCancelling = false,
    this.cancelError,
    this.isClosing = false,
    this.closeError,
    this.closeSucceeded = false,
    this.isFulfillingRaffle = false,
    this.fulfillRaffleError,
    this.fulfilledRaffleWin,
    this.isUpdating = false,
    this.updateError,
    this.isDeleting = false,
    this.deleteError,
    this.isReactivating = false,
    this.reactivateError,
    this.myBids = const [],
    this.myBidsLoading = false,
    this.myBidsLoadingMore = false,
    this.myBidsHasMore = false,
    this.myBidsCurrentPage = 1,
    this.auctionBirds = const [],
    this.auctionBirdsLoading = false,
    this.isCreatingBird = false,
    this.createdBird,
    this.birdCreateError,
    this.isManagingBird = false,
    this.birdManageError,
    this.sellerTerms = const [],
    this.sellerTermsLoading = false,
    this.isManagingTerm = false,
    this.termError,
    this.raceHistoryByRingNumber = const {},
    this.isLoadingRaceHistory = false,
  });

  AuctionsState copyWith({
    AuctionsStatus? status,
    List<AuctionModel>? auctions,
    List<AuctionModel>? endingSoonAuctions,
    bool? auctionsHasMore,
    int? auctionsCurrentPage,
    bool? auctionsLoadingMore,
    AuctionModel? selectedAuction,
    bool clearSelectedAuction = false,
    List<BidModel>? bids,
    List<AssetRatingModel>? reviews,
    AuctionItemModel? selectedItemDetail,
    bool clearSelectedItemDetail = false,
    List<BidModel>? itemBids,
    List<AssetRatingModel>? itemReviews,
    bool? isItemLoading,
    String? activeFilter,
    String? errorMessage,
    bool clearError = false,
    bool? isBidding,
    bool? isChallengingBidder,
    String? challengeError,
    bool clearChallengeError = false,
    int? challengeSentTick,
    bool? isPickingRival,
    String? pickRivalError,
    bool clearPickRivalError = false,
    int? rivalPickedTick,
    List<BirdSummaryModel>? sellerBirds,
    bool? sellerBirdsLoading,
    bool? isCreating,
    String? createError,
    bool clearCreateError = false,
    AuctionModel? createdAuction,
    bool clearCreatedAuction = false,
    Set<int>? availableForAuctionBirdIds,
    bool clearAvailableBirdIds = false,
    bool? isCancelling,
    String? cancelError,
    bool clearCancelError = false,
    bool? isClosing,
    String? closeError,
    bool clearCloseError = false,
    bool? closeSucceeded,
    bool? isFulfillingRaffle,
    String? fulfillRaffleError,
    bool clearFulfillRaffleError = false,
    AuctionRaffleWinModel? fulfilledRaffleWin,
    bool? isUpdating,
    String? updateError,
    bool clearUpdateError = false,
    bool? isDeleting,
    String? deleteError,
    bool clearDeleteError = false,
    bool? isReactivating,
    String? reactivateError,
    bool clearReactivateError = false,
    List<BidModel>? myBids,
    bool? myBidsLoading,
    bool? myBidsLoadingMore,
    bool? myBidsHasMore,
    int? myBidsCurrentPage,
    List<AuctionBirdModel>? auctionBirds,
    bool? auctionBirdsLoading,
    bool? isCreatingBird,
    AuctionBirdModel? createdBird,
    bool clearCreatedBird = false,
    String? birdCreateError,
    bool clearBirdCreateError = false,
    bool? isManagingBird,
    String? birdManageError,
    bool clearBirdManageError = false,
    List<SellerTermModel>? sellerTerms,
    bool? sellerTermsLoading,
    bool? isManagingTerm,
    String? termError,
    bool clearTermError = false,
    Map<String, List<RaceResultModel>>? raceHistoryByRingNumber,
    bool? isLoadingRaceHistory,
  }) =>
      AuctionsState(
        status: status ?? this.status,
        auctions: auctions ?? this.auctions,
        endingSoonAuctions: endingSoonAuctions ?? this.endingSoonAuctions,
        auctionsHasMore: auctionsHasMore ?? this.auctionsHasMore,
        auctionsCurrentPage: auctionsCurrentPage ?? this.auctionsCurrentPage,
        auctionsLoadingMore: auctionsLoadingMore ?? this.auctionsLoadingMore,
        selectedAuction: clearSelectedAuction ? null : (selectedAuction ?? this.selectedAuction),
        bids: bids ?? this.bids,
        reviews: reviews ?? this.reviews,
        selectedItemDetail: clearSelectedItemDetail
            ? null
            : (selectedItemDetail ?? this.selectedItemDetail),
        itemBids: itemBids ?? this.itemBids,
        itemReviews: itemReviews ?? this.itemReviews,
        isItemLoading: isItemLoading ?? this.isItemLoading,
        activeFilter: activeFilter ?? this.activeFilter,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        isBidding: isBidding ?? this.isBidding,
        isChallengingBidder: isChallengingBidder ?? this.isChallengingBidder,
        challengeError:
            clearChallengeError ? null : (challengeError ?? this.challengeError),
        challengeSentTick: challengeSentTick ?? this.challengeSentTick,
        isPickingRival: isPickingRival ?? this.isPickingRival,
        pickRivalError:
            clearPickRivalError ? null : (pickRivalError ?? this.pickRivalError),
        rivalPickedTick: rivalPickedTick ?? this.rivalPickedTick,
        sellerBirds: sellerBirds ?? this.sellerBirds,
        sellerBirdsLoading: sellerBirdsLoading ?? this.sellerBirdsLoading,
        isCreating: isCreating ?? this.isCreating,
        createError: clearCreateError ? null : (createError ?? this.createError),
        createdAuction: clearCreatedAuction ? null : (createdAuction ?? this.createdAuction),
        availableForAuctionBirdIds: clearAvailableBirdIds
            ? null
            : (availableForAuctionBirdIds ?? this.availableForAuctionBirdIds),
        isCancelling: isCancelling ?? this.isCancelling,
        cancelError: clearCancelError ? null : (cancelError ?? this.cancelError),
        isClosing: isClosing ?? this.isClosing,
        closeError: clearCloseError ? null : (closeError ?? this.closeError),
        closeSucceeded: closeSucceeded ?? this.closeSucceeded,
        isFulfillingRaffle: isFulfillingRaffle ?? this.isFulfillingRaffle,
        fulfillRaffleError: clearFulfillRaffleError
            ? null
            : (fulfillRaffleError ?? this.fulfillRaffleError),
        fulfilledRaffleWin: fulfilledRaffleWin ?? this.fulfilledRaffleWin,
        isUpdating: isUpdating ?? this.isUpdating,
        updateError: clearUpdateError ? null : (updateError ?? this.updateError),
        isDeleting: isDeleting ?? this.isDeleting,
        deleteError: clearDeleteError ? null : (deleteError ?? this.deleteError),
        isReactivating: isReactivating ?? this.isReactivating,
        reactivateError:
            clearReactivateError ? null : (reactivateError ?? this.reactivateError),
        myBids: myBids ?? this.myBids,
        myBidsLoading: myBidsLoading ?? this.myBidsLoading,
        myBidsLoadingMore: myBidsLoadingMore ?? this.myBidsLoadingMore,
        myBidsHasMore: myBidsHasMore ?? this.myBidsHasMore,
        myBidsCurrentPage: myBidsCurrentPage ?? this.myBidsCurrentPage,
        auctionBirds: auctionBirds ?? this.auctionBirds,
        auctionBirdsLoading: auctionBirdsLoading ?? this.auctionBirdsLoading,
        isCreatingBird: isCreatingBird ?? this.isCreatingBird,
        createdBird: clearCreatedBird ? null : (createdBird ?? this.createdBird),
        birdCreateError: clearBirdCreateError ? null : (birdCreateError ?? this.birdCreateError),
        isManagingBird: isManagingBird ?? this.isManagingBird,
        birdManageError: clearBirdManageError ? null : (birdManageError ?? this.birdManageError),
        sellerTerms: sellerTerms ?? this.sellerTerms,
        sellerTermsLoading: sellerTermsLoading ?? this.sellerTermsLoading,
        isManagingTerm: isManagingTerm ?? this.isManagingTerm,
        termError: clearTermError ? null : (termError ?? this.termError),
        raceHistoryByRingNumber:
            raceHistoryByRingNumber ?? this.raceHistoryByRingNumber,
        isLoadingRaceHistory: isLoadingRaceHistory ?? this.isLoadingRaceHistory,
      );

  @override
  List<Object?> get props => [
        status,
        auctions,
        endingSoonAuctions,
        auctionsHasMore,
        auctionsCurrentPage,
        auctionsLoadingMore,
        selectedAuction?.id,
        bids,
        reviews,
        selectedItemDetail,
        itemBids,
        itemReviews,
        isItemLoading,
        activeFilter,
        errorMessage,
        isBidding,
        isChallengingBidder,
        challengeError,
        challengeSentTick,
        isPickingRival,
        pickRivalError,
        rivalPickedTick,
        sellerBirds,
        sellerBirdsLoading,
        isCreating,
        createError,
        createdAuction?.id,
        availableForAuctionBirdIds,
        isCancelling,
        cancelError,
        isClosing,
        closeError,
        closeSucceeded,
        isFulfillingRaffle,
        fulfillRaffleError,
        fulfilledRaffleWin?.id,
        isUpdating,
        updateError,
        isDeleting,
        deleteError,
        isReactivating,
        reactivateError,
        myBids,
        myBidsLoading,
        myBidsLoadingMore,
        myBidsHasMore,
        myBidsCurrentPage,
        auctionBirds,
        auctionBirdsLoading,
        isCreatingBird,
        createdBird?.id,
        birdCreateError,
        isManagingBird,
        birdManageError,
        sellerTerms,
        sellerTermsLoading,
        isManagingTerm,
        termError,
        raceHistoryByRingNumber,
        isLoadingRaceHistory,
      ];
}
