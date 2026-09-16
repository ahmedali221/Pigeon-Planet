import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../favorites/model/favorites_repository.dart';
import '../../races/model/race_model.dart';
import '../../races/model/races_repository.dart';
import '../model/asset_rating_model.dart';
import '../model/auction_bird_model.dart';
import '../model/auction_create_payload.dart';
import '../model/auction_item_model.dart';
import '../model/auction_model.dart';
import '../model/auction_raffle_win_model.dart';
import '../model/auctions_repository.dart';
import '../model/bid_model.dart';
import '../model/bird_summary_model.dart';
import '../model/datasources/auctions_remote_datasource.dart';
import '../model/seller_term_model.dart';

part 'auctions_event.dart';
part 'auctions_state.dart';

class AuctionsBloc extends Bloc<AuctionsEvent, AuctionsState> {
  final AuctionsRepository _repository;
  final RacesRepository _racesRepository;
  final FavoritesRepository _favoritesRepository;

  AuctionsBloc({
    required AuctionsRepository repository,
    required RacesRepository racesRepository,
    required FavoritesRepository favoritesRepository,
  })  : _repository = repository,
        _racesRepository = racesRepository,
        _favoritesRepository = favoritesRepository,
        super(const AuctionsState()) {
    on<AuctionsStarted>(_onStarted);
    on<AuctionsRefreshRequested>(_onRefresh);
    on<AuctionsEndingSoonRequested>(_onEndingSoonRequested);
    on<AuctionsPricesPollTick>(_onPricesPollTick);
    on<AuctionsLoadMoreRequested>(_onLoadMore);
    on<AuctionsFilterChanged>(_onFilterChanged);
    on<AuctionDetailRequested>(_onDetailRequested);
    on<AuctionDetailSilentRefresh>(_onDetailSilentRefresh);
    on<AuctionBidPlaced>(_onBidPlaced);
    on<AuctionSellerBirdsRequested>(_onSellerBirdsRequested);
    on<AuctionAvailableBirdIdsRequested>(_onAvailableBirdIdsRequested);
    on<AuctionCreateRequested>(_onCreateRequested);
    on<AuctionItemDetailRequested>(_onItemDetailRequested);
    on<AuctionItemFavoriteToggled>(_onItemFavoriteToggled);
    on<AuctionBidderChallengeSent>(_onBidderChallengeSent);
    on<AuctionRivalPicked>(_onRivalPicked);
    on<AuctionItemBidsPollTick>(_onItemBidsPollTick);
    on<AuctionCancelRequested>(_onCancelRequested);
    on<AuctionCloseRequested>(_onCloseRequested);
    on<AuctionRaffleFulfillRequested>(_onRaffleFulfillRequested);
    on<AuctionUpdateRequested>(_onUpdateRequested);
    on<AuctionReactivateRequested>(_onReactivateRequested);
    on<AuctionDeleteRequested>(_onDeleteRequested);
    on<AuctionMyBidsLoadRequested>(_onMyBidsLoad);
    on<AuctionMyBidsLoadMoreRequested>(_onMyBidsLoadMore);
    on<AuctionBirdsRequested>(_onAuctionBirdsRequested);
    on<AuctionBirdCreateRequested>(_onAuctionBirdCreateRequested);
    on<AuctionBirdUpdateRequested>(_onAuctionBirdUpdateRequested);
    on<AuctionBirdDeleteRequested>(_onAuctionBirdDeleteRequested);
    on<SellerTermsRequested>(_onSellerTermsRequested);
    on<SellerTermCreateRequested>(_onSellerTermCreateRequested);
    on<SellerTermUpdateRequested>(_onSellerTermUpdateRequested);
    on<SellerTermDeleteRequested>(_onSellerTermDeleteRequested);
  }

  Future<void> _onRefresh(
    AuctionsRefreshRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    // Re-apply the current filter so seller context is preserved on refresh
    if (state.activeFilter != 'all' && state.activeFilter.isNotEmpty) {
      await _onFilterChanged(AuctionsFilterChanged(state.activeFilter), emit);
    } else {
      await _onStarted(event, emit);
    }
  }

  Future<void> _onPricesPollTick(
    AuctionsPricesPollTick event,
    Emitter<AuctionsState> emit,
  ) async {
    if (state.auctions.isEmpty) return;
    final fresh = await _fetchAuctionsForFilter(state.activeFilter);
    if (fresh.isEmpty) return;

    // Merge by id — update prices/bids on auctions already on screen without
    // resetting scroll position, loaded-more pages, or the loading status.
    final freshById = {for (final a in fresh) a.id: a};
    final merged =
        state.auctions.map((a) => freshById[a.id] ?? a).toList();
    emit(state.copyWith(auctions: merged));
  }

  /// Same auction sources `_onStarted`/`_onFilterChanged` use, extracted so
  /// the price-poll tick can quietly refetch without touching pagination
  /// state. Only covers the non-paginated filters actually reachable from
  /// the auctions list pages ('all' via AuctionsStarted, 'my_auctions' for
  /// sellers) plus the other my_* variants for consistency.
  Future<List<AuctionModel>> _fetchAuctionsForFilter(String filter) async {
    switch (filter) {
      case 'all':
        final results = await Future.wait([
          _repository.getActiveAuctions(),
          _repository.getUpcomingAuctions(),
        ]);
        return [
          ...results[0].fold((_) => <AuctionModel>[], (l) => l),
          ...results[1].fold((_) => <AuctionModel>[], (l) => l),
        ];
      case 'active':
        final result = await _repository.getActiveAuctions();
        return result.fold((_) => <AuctionModel>[], (l) => l);
      case 'my_auctions':
      case 'my_active':
      case 'my_ended':
      case 'my_cancelled':
        final status = filter == 'my_auctions' ? null : filter.replaceFirst('my_', '');
        final result = await _repository.getMyAuctions(status: status);
        return result.fold((_) => <AuctionModel>[], (l) => l);
      default:
        return const [];
    }
  }

  Future<void> _onStarted(
    AuctionsEvent event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(status: AuctionsStatus.loading, clearError: true, clearSelectedAuction: true));

    // Fetch active (ongoing + ending soon) and upcoming auctions separately —
    // the generic paginated list is ordered by creation date, not lifecycle
    // state, so a single page can miss whole categories (e.g. upcoming
    // auctions created long ago end up buried on later pages).
    final results = await Future.wait([
      _repository.getActiveAuctions(),
      _repository.getUpcomingAuctions(),
    ]);
    final activeResult = results[0];
    final upcomingResult = results[1];

    if (activeResult.isLeft() && upcomingResult.isLeft()) {
      final failure = activeResult.fold((f) => f, (_) => null)!;
      emit(state.copyWith(status: AuctionsStatus.error, errorMessage: failure.message));
      return;
    }

    final active = activeResult.fold((_) => <AuctionModel>[], (l) => l);
    final upcoming = upcomingResult.fold((_) => <AuctionModel>[], (l) => l);

    emit(state.copyWith(
        status: AuctionsStatus.loaded,
        auctions: [...active, ...upcoming],
        auctionsHasMore: false,
        auctionsCurrentPage: 1,
        auctionsLoadingMore: false,
        activeFilter: 'all'));
  }

  Future<void> _onEndingSoonRequested(
    AuctionsEndingSoonRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    final result = await _repository.getEndingSoon(minutes: event.minutes);
    result.fold(
      (_) {}, // keep the client-side fallback if the endpoint call fails
      (auctions) => emit(state.copyWith(endingSoonAuctions: auctions)),
    );
  }

  Future<void> _onLoadMore(
    AuctionsLoadMoreRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    if (state.activeFilter != 'all' ||
        !state.auctionsHasMore ||
        state.auctionsLoadingMore) {
      return;
    }
    final nextPage = state.auctionsCurrentPage + 1;
    emit(state.copyWith(auctionsLoadingMore: true, clearError: true));
    final result = await _repository.getAuctions(page: nextPage);
    result.fold(
      (f) => emit(state.copyWith(
        auctionsLoadingMore: false,
        errorMessage: f.message,
      )),
      (page) => emit(state.copyWith(
        auctionsLoadingMore: false,
        auctions: [...state.auctions, ...page.items],
        auctionsHasMore: page.hasMore,
        auctionsCurrentPage: nextPage,
      )),
    );
  }

  Future<void> _onFilterChanged(
    AuctionsFilterChanged event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(
        status: AuctionsStatus.loading, activeFilter: event.filter, clearError: true));

    Either<Failure, List<AuctionModel>>? listResult;
    Either<Failure, AuctionPageResult>? pageResult;
    switch (event.filter) {
      case 'active':
        listResult = await _repository.getActiveAuctions();
        break;
      case 'my_auctions':
      case 'my_active':
      case 'my_ended':
      case 'my_cancelled':
        final status = event.filter == 'my_auctions' ? null : event.filter.replaceFirst('my_', '');
        listResult = await _repository.getMyAuctions(status: status);
        break;
      default:
        pageResult = await _repository.getAuctions(page: 1);
    }

    if (pageResult != null) {
      pageResult.fold(
        (f) => emit(state.copyWith(
            status: AuctionsStatus.error, errorMessage: f.message)),
        (page) => emit(state.copyWith(
          status: AuctionsStatus.loaded,
          auctions: page.items,
          auctionsHasMore: page.hasMore,
          auctionsCurrentPage: 1,
          auctionsLoadingMore: false,
        )),
      );
      return;
    }

    listResult!.fold(
      (f) => emit(state.copyWith(
          status: AuctionsStatus.error, errorMessage: f.message)),
      (list) => emit(state.copyWith(
        status: AuctionsStatus.loaded,
        auctions: list,
        auctionsHasMore: false,
        auctionsCurrentPage: 1,
        auctionsLoadingMore: false,
      )),
    );
  }

  Future<void> _onDetailRequested(
    AuctionDetailRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(status: AuctionsStatus.loading));
    final result = await _repository.getAuctionDetail(event.auctionId);

    if (result.isLeft()) {
      final failure = result.fold((f) => f, (_) => null)!;
      emit(state.copyWith(status: AuctionsStatus.error, errorMessage: failure.message));
      return;
    }

    final auction = result.getOrElse(() => throw StateError('unreachable'));

    List<BidModel> bids = [];
    List<AssetRatingModel> reviews = [];

    if (auction.items.isNotEmpty) {
      final firstItem = auction.items.first;
      final bidsResult = await _repository.getBidsForItem(firstItem.id);
      bids = bidsResult.fold((_) => [], (b) => b);

      // Fetch ratings for every bird across all items in parallel, then merge.
      final birdIds = auction.items
          .map((item) => item.bird.id)
          .toSet(); // deduplicate (e.g. PAIR shares a single item)
      final ratingResults = await Future.wait(
        birdIds.map((id) => _repository.getAssetRatings(id)),
      );
      reviews = ratingResults
          .expand((result) => result.fold((_) => <AssetRatingModel>[], (r) => r))
          .toList();
    }

    emit(state.copyWith(
      status: AuctionsStatus.detail,
      selectedAuction: auction,
      bids: bids,
      reviews: reviews,
      raceHistoryByRingNumber: const {},
    ));

    // Racing auctions are ordered/classified by each bird's past race
    // results (req #3/#4) — fetch them once the auction itself has loaded.
    if (auction.auctionType == 'racing' && auction.items.length > 1) {
      await _loadRaceHistoryForItems(auction.items, emit);
    }
  }

  Future<void> _onDetailSilentRefresh(
    AuctionDetailSilentRefresh event,
    Emitter<AuctionsState> emit,
  ) async {
    final result = await _repository.getAuctionDetail(event.auctionId);
    final auction = result.fold((_) => null, (a) => a);
    if (auction == null) return;
    emit(state.copyWith(selectedAuction: auction));
  }

  Future<void> _loadRaceHistoryForItems(
    List<AuctionItemModel> items,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isLoadingRaceHistory: true));
    final ringNumbers =
        items.map((item) => item.bird.ringNumber).toSet().where((r) => r.isNotEmpty);
    final results = await Future.wait(ringNumbers.map((ring) async {
      final result = await _racesRepository.searchResults(birdRingNumber: ring);
      return MapEntry(ring, result.fold((_) => <RaceResultModel>[], (p) => p.results));
    }));
    emit(state.copyWith(
      isLoadingRaceHistory: false,
      raceHistoryByRingNumber: Map.fromEntries(results),
    ));
  }

  Future<void> _onBidPlaced(
    AuctionBidPlaced event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isBidding: true));
    final result = await _repository.placeBid(
      event.itemId,
      event.amount,
      bidMode: event.bidMode,
    );
    await result.fold(
      (f) async {
        emit(state.copyWith(isBidding: false, errorMessage: f.message));
        // A rejection usually means someone else's bid landed first — refresh
        // the current price so a retry (or reopening the bid sheet) starts
        // from the real minimum instead of repeating the same stale amount.
        await _onItemBidsPollTick(
          AuctionItemBidsPollTick(event.itemId, auctionId: state.selectedAuction?.id),
          emit,
        );
      },
      (newBid) async {
        // Show the bid immediately, optimistically, using the row the
        // server just handed back — don't wait on a follow-up GET, which
        // can lag (or silently fail) and leave the list looking unchanged.
        // clearError: true is essential here — otherwise a stale
        // errorMessage from an earlier failed bid on this item lingers in
        // state and the detail page's listener (which fires on any
        // isBidding true→false transition) re-shows it as if THIS bid had
        // failed, even though it just succeeded.
        final currentItem = state.selectedItemDetail;
        final patchedItem = currentItem != null && currentItem.id == event.itemId
            ? currentItem.copyWithMyBid(event.amount)
            : currentItem;
        emit(state.copyWith(
          isBidding: false,
          itemBids: [newBid, ...state.itemBids],
          selectedItemDetail: patchedItem,
          clearError: true,
        ));
        // Refresh auction detail (updates item prices in the overview list).
        if (state.selectedAuction != null) {
          await _onDetailRequested(
            AuctionDetailRequested(state.selectedAuction!.id),
            emit,
          );
        }
        // Reconcile with the server's canonical bid list/price in the
        // background (in case someone else outbid in the meantime).
        await _onItemBidsPollTick(
          AuctionItemBidsPollTick(event.itemId, auctionId: state.selectedAuction?.id),
          emit,
        );
      },
    );
  }

  Future<void> _onItemBidsPollTick(
    AuctionItemBidsPollTick event,
    Emitter<AuctionsState> emit,
  ) async {
    final bidsResult = await _repository.getBidsForItem(event.itemId);
    final itemResult = await _repository.getAuctionItemDetail(event.itemId);
    AuctionModel? refreshedAuction;
    if (event.auctionId != null) {
      final auctionResult = await _repository.getAuctionDetail(event.auctionId!);
      refreshedAuction = auctionResult.fold((_) => null, (a) => a);
    }
    emit(state.copyWith(
      itemBids: bidsResult.fold((_) => state.itemBids, (b) => b),
      selectedItemDetail:
          itemResult.fold((_) => state.selectedItemDetail, (i) => i),
      selectedAuction: refreshedAuction,
    ));
  }

  Future<void> _onItemDetailRequested(
    AuctionItemDetailRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isItemLoading: true, clearSelectedItemDetail: true));
    final itemResult = await _repository.getAuctionItemDetail(event.itemId);
    final bidsResult = await _repository.getBidsForItem(event.itemId);
    final reviewsResult = await _repository.getAssetRatings(event.birdId);
    emit(state.copyWith(
      isItemLoading: false,
      selectedItemDetail: itemResult.fold((_) => null, (item) => item),
      itemBids: bidsResult.fold((_) => [], (b) => b),
      itemReviews: reviewsResult.fold((_) => [], (r) => r),
    ));
  }

  Future<void> _onItemFavoriteToggled(
    AuctionItemFavoriteToggled event,
    Emitter<AuctionsState> emit,
  ) async {
    final current = state.selectedItemDetail;
    if (current == null || current.id != event.itemId) return;

    // Optimistic flip, reconciled with the server's actual result below.
    emit(state.copyWith(
      selectedItemDetail: current.copyWithFavorite(!event.currentlyFavorited),
    ));

    final result = await _favoritesRepository.toggleFavorite(
      auctionItemId: event.itemId,
    );
    result.fold(
      (_) {
        // Revert on failure.
        if (state.selectedItemDetail?.id == event.itemId) {
          emit(state.copyWith(
            selectedItemDetail: current,
          ));
        }
      },
      (isFavorited) {
        if (state.selectedItemDetail?.id == event.itemId) {
          emit(state.copyWith(
            selectedItemDetail: current.copyWithFavorite(isFavorited),
          ));
        }
      },
    );
  }

  Future<void> _onBidderChallengeSent(
    AuctionBidderChallengeSent event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isChallengingBidder: true, clearChallengeError: true));
    final result = await _repository.challengeBidder(
      event.itemId,
      event.targetBidId,
    );
    result.fold(
      (f) => emit(state.copyWith(
        isChallengingBidder: false,
        challengeError: f.message,
      )),
      (_) => emit(state.copyWith(
        isChallengingBidder: false,
        challengeSentTick: state.challengeSentTick + 1,
      )),
    );
  }

  Future<void> _onRivalPicked(
    AuctionRivalPicked event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isPickingRival: true, clearPickRivalError: true));
    final result = await _repository.pickRival(
      event.itemId,
      event.targetBidId,
    );
    result.fold(
      (f) => emit(state.copyWith(
        isPickingRival: false,
        pickRivalError: f.message,
      )),
      (_) {
        // The pick endpoint doesn't echo the created row back — patch
        // optimistically with what the caller already knew (the username
        // they tapped) rather than waiting on a follow-up item refetch.
        final currentItem = state.selectedItemDetail;
        final patchedItem =
            currentItem != null && currentItem.id == event.itemId
                ? currentItem.copyWithRivalPick(
                    RivalPickModel(
                      id: event.targetBidId,
                      rivalUsername: event.rivalUsername,
                      created: DateTime.now(),
                    ),
                  )
                : currentItem;
        emit(state.copyWith(
          isPickingRival: false,
          selectedItemDetail: patchedItem,
          rivalPickedTick: state.rivalPickedTick + 1,
        ));
      },
    );
  }

  Future<void> _onSellerBirdsRequested(
    AuctionSellerBirdsRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(sellerBirdsLoading: true, clearCreateError: true));
    final result = await _repository.getSellerBirds(
      mineOnly: event.mineOnly,
      availableForAuction: event.availableForAuction,
    );
    result.fold(
      (f) => emit(state.copyWith(sellerBirdsLoading: false, createError: f.message)),
      (birds) => emit(state.copyWith(sellerBirdsLoading: false, sellerBirds: birds)),
    );
  }

  Future<void> _onAvailableBirdIdsRequested(
    AuctionAvailableBirdIdsRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    final result = await _repository.getSellerBirds(
      mineOnly: true,
      availableForAuction: true,
    );
    result.fold(
      (_) {},
      (birds) => emit(state.copyWith(
        availableForAuctionBirdIds: birds.map((b) => b.id).toSet(),
      )),
    );
  }

  Future<void> _onCreateRequested(
    AuctionCreateRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isCreating: true, clearCreateError: true));
    final result = await _repository.createAuction(event.payload);
    Failure? failure;
    AuctionModel? auction;
    result.fold(
      (f) => failure = f,
      (created) => auction = created,
    );

    if (failure != null) {
      // The current API creates auction birds in a preceding request. Clean
      // up only IDs explicitly owned by this submission so a failed auction
      // cannot leave orphaned records or delete an existing seller bird.
      await Future.wait(
        event.rollbackBirdIds.map((id) async {
          try {
            await _repository.deleteAuctionBird(id);
          } catch (_) {
            // Preserve the original auction failure in the UI even if one
            // cleanup request is temporarily unavailable.
          }
        }),
      );
      emit(state.copyWith(isCreating: false, createError: failure!.message));
      return;
    }

    emit(state.copyWith(isCreating: false, createdAuction: auction));
  }

  Future<void> _onCancelRequested(
    AuctionCancelRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isCancelling: true, clearCancelError: true));
    final result = await _repository.cancelAuction(event.auctionId);
    await result.fold(
      (f) async => emit(state.copyWith(isCancelling: false, cancelError: f.message)),
      (_) async {
        emit(state.copyWith(isCancelling: false));
        add(const AuctionsFilterChanged('my_auctions'));
      },
    );
  }

  Future<void> _onCloseRequested(
    AuctionCloseRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(
      isClosing: true,
      clearCloseError: true,
      closeSucceeded: false,
    ));
    final result = await _repository.closeAuction(event.auctionId);
    await result.fold(
      (f) async =>
          emit(state.copyWith(isClosing: false, closeError: f.message)),
      (_) async {
        emit(state.copyWith(isClosing: false, closeSucceeded: true));
        // Refresh the item in place so the settled status (sold/unsold,
        // winner, payment CTA) replaces the live-bidding UI immediately.
        if (event.itemId != null && event.birdId != null) {
          add(AuctionItemDetailRequested(
            itemId: event.itemId!,
            birdId: event.birdId!,
          ));
        }
      },
    );
  }

  Future<void> _onRaffleFulfillRequested(
    AuctionRaffleFulfillRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(
      isFulfillingRaffle: true,
      clearFulfillRaffleError: true,
    ));
    final result = await _repository.fulfillRaffle(event.auctionId);
    result.fold(
      (f) => emit(state.copyWith(
        isFulfillingRaffle: false,
        fulfillRaffleError: f.message,
      )),
      (raffleWin) => emit(state.copyWith(
        isFulfillingRaffle: false,
        fulfilledRaffleWin: raffleWin,
      )),
    );
  }

  Future<void> _onUpdateRequested(
    AuctionUpdateRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isUpdating: true, clearUpdateError: true));
    final result = await _repository.updateAuction(
      event.auctionId,
      title: event.title,
      description: event.description,
      tags: event.tags,
      startTime: event.startTime,
      endTime: event.endTime,
    );
    result.fold(
      (f) => emit(state.copyWith(isUpdating: false, updateError: f.message)),
      (auction) {
        final updated = state.auctions.map((a) => a.id == auction.id ? auction : a).toList();
        emit(state.copyWith(
          isUpdating: false,
          selectedAuction: auction,
          auctions: updated,
        ));
      },
    );
  }

  Future<void> _onReactivateRequested(
    AuctionReactivateRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isReactivating: true, clearReactivateError: true));
    final result = await _repository.reactivateAuction(
      event.auctionId,
      startTime: event.startTime,
      endTime: event.endTime,
    );
    result.fold(
      (f) => emit(state.copyWith(isReactivating: false, reactivateError: f.message)),
      (auction) {
        final updated = state.auctions.map((a) => a.id == auction.id ? auction : a).toList();
        emit(state.copyWith(
          isReactivating: false,
          selectedAuction: auction,
          auctions: updated,
        ));
      },
    );
  }

  Future<void> _onDeleteRequested(
    AuctionDeleteRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isDeleting: true, clearDeleteError: true));
    final result = await _repository.deleteAuction(event.auctionId);
    result.fold(
      (f) => emit(state.copyWith(isDeleting: false, deleteError: f.message)),
      (_) => emit(state.copyWith(
        isDeleting: false,
        auctions: state.auctions.where((a) => a.id != event.auctionId).toList(),
      )),
    );
  }

  Future<void> _onMyBidsLoad(
    AuctionMyBidsLoadRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(myBidsLoading: true));
    final result = await _repository.getMyBids(page: 1);
    result.fold(
      (f) => emit(state.copyWith(myBidsLoading: false)),
      (page) => emit(state.copyWith(
        myBidsLoading: false,
        myBids: page.items,
        myBidsHasMore: page.hasMore,
        myBidsCurrentPage: 1,
        myBidsLoadingMore: false,
      )),
    );
  }

  Future<void> _onMyBidsLoadMore(
    AuctionMyBidsLoadMoreRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    if (!state.myBidsHasMore || state.myBidsLoadingMore) return;
    final nextPage = state.myBidsCurrentPage + 1;
    emit(state.copyWith(myBidsLoadingMore: true));
    final result = await _repository.getMyBids(page: nextPage);
    result.fold(
      (f) => emit(state.copyWith(myBidsLoadingMore: false)),
      (page) => emit(state.copyWith(
        myBidsLoadingMore: false,
        myBids: [...state.myBids, ...page.items],
        myBidsHasMore: page.hasMore,
        myBidsCurrentPage: nextPage,
      )),
    );
  }

  // ── Auction Birds ───────────────────────────────────────────────────────────

  Future<void> _onAuctionBirdsRequested(
    AuctionBirdsRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(auctionBirdsLoading: true));
    final result = await _repository.getAuctionBirds();
    result.fold(
      (f) => emit(state.copyWith(auctionBirdsLoading: false)),
      (birds) => emit(state.copyWith(auctionBirdsLoading: false, auctionBirds: birds)),
    );
  }

  Future<void> _onAuctionBirdCreateRequested(
    AuctionBirdCreateRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isCreatingBird: true, clearBirdCreateError: true));
    final result = await _repository.createAuctionBird(event.data);
    result.fold(
      (f) => emit(state.copyWith(isCreatingBird: false, birdCreateError: f.message)),
      (bird) => emit(state.copyWith(
        isCreatingBird: false,
        createdBird: bird,
        auctionBirds: [...state.auctionBirds, bird],
      )),
    );
  }

  Future<void> _onAuctionBirdUpdateRequested(
    AuctionBirdUpdateRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isManagingBird: true, clearBirdManageError: true));
    final result = await _repository.updateAuctionBird(event.id, event.data);
    result.fold(
      (f) => emit(state.copyWith(isManagingBird: false, birdManageError: f.message)),
      (bird) => emit(state.copyWith(
        isManagingBird: false,
        auctionBirds: state.auctionBirds.map((b) => b.id == bird.id ? bird : b).toList(),
      )),
    );
  }

  Future<void> _onAuctionBirdDeleteRequested(
    AuctionBirdDeleteRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isManagingBird: true, clearBirdManageError: true));
    final result = await _repository.deleteAuctionBird(event.id);
    result.fold(
      (f) => emit(state.copyWith(isManagingBird: false, birdManageError: f.message)),
      (_) => emit(state.copyWith(
        isManagingBird: false,
        auctionBirds: state.auctionBirds.where((b) => b.id != event.id).toList(),
      )),
    );
  }

  // ── Seller Terms ────────────────────────────────────────────────────────────

  Future<void> _onSellerTermsRequested(
    SellerTermsRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(sellerTermsLoading: true));
    final result = await _repository.getSellerTerms();
    result.fold(
      (f) => emit(state.copyWith(sellerTermsLoading: false)),
      (terms) => emit(state.copyWith(sellerTermsLoading: false, sellerTerms: terms)),
    );
  }

  Future<void> _onSellerTermCreateRequested(
    SellerTermCreateRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isManagingTerm: true, clearTermError: true));
    final result = await _repository.createSellerTerm(event.title, event.body);
    result.fold(
      (f) => emit(state.copyWith(isManagingTerm: false, termError: f.message)),
      (term) => emit(state.copyWith(
        isManagingTerm: false,
        sellerTerms: [...state.sellerTerms, term],
      )),
    );
  }

  Future<void> _onSellerTermUpdateRequested(
    SellerTermUpdateRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isManagingTerm: true, clearTermError: true));
    final result = await _repository.updateSellerTerm(event.id, event.title, event.body);
    result.fold(
      (f) => emit(state.copyWith(isManagingTerm: false, termError: f.message)),
      (updated) => emit(state.copyWith(
        isManagingTerm: false,
        sellerTerms: state.sellerTerms.map((t) => t.id == updated.id ? updated : t).toList(),
      )),
    );
  }

  Future<void> _onSellerTermDeleteRequested(
    SellerTermDeleteRequested event,
    Emitter<AuctionsState> emit,
  ) async {
    emit(state.copyWith(isManagingTerm: true, clearTermError: true));
    final result = await _repository.deleteSellerTerm(event.id);
    result.fold(
      (f) => emit(state.copyWith(isManagingTerm: false, termError: f.message)),
      (_) => emit(state.copyWith(
        isManagingTerm: false,
        sellerTerms: state.sellerTerms.where((t) => t.id != event.id).toList(),
      )),
    );
  }

}
