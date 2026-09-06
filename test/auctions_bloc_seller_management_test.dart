// Seller-side auction management flows through AuctionsBloc: my-auctions
// filter, cancel, close (with in-place item refresh), post-auction raffle
// fulfillment, Bidder Duel challenge, and Admin/Rival target picks. Also
// covers seller terms create.
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/auctions/model/auction_bird_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_item_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_raffle_win_model.dart';
import 'package:pigeon_planet/features/auctions/model/auctions_repository_impl.dart';
import 'package:pigeon_planet/features/auctions/model/seller_term_model.dart';
import 'package:pigeon_planet/features/auctions/viewmodel/auctions_bloc.dart';

import 'auctions_fake_datasource.dart';

AuctionModel _sellerAuction(int id, {String status = 'active'}) => AuctionModel(
      id: id,
      title: 'Seller auction $id',
      description: '',
      auctionType: 'single',
      auctionTypeDisplay: 'Single',
      status: status,
      sellerNickname: 'seller_1',
      startTime: DateTime.parse('2026-09-01T10:00:00Z'),
      endTime: DateTime.parse('2026-09-05T10:00:00Z'),
      isActive: status == 'active',
      isEnded: status == 'ended',
      minBidIncrement: 5.0,
      currency: 'EGP',
      isOwner: true,
    );

AuctionsBloc _buildBloc(FakeAuctionsRemoteDataSource fake) => AuctionsBloc(
      repository: AuctionsRepositoryImpl(fake),
      racesRepository: FakeRacesRepository(),
      favoritesRepository: FakeFavoritesRepository(),
    );

void main() {
  test('AuctionsFilterChanged("my_auctions") loads the seller-scoped list', () async {
    final fake = FakeAuctionsRemoteDataSource()
      ..myAuctions = [_sellerAuction(1), _sellerAuction(2)];
    final bloc = _buildBloc(fake);

    bloc.add(const AuctionsFilterChanged('my_auctions'));
    await bloc.stream.firstWhere((s) => s.status == AuctionsStatus.loaded);

    expect(bloc.state.auctions.map((a) => a.id), [1, 2]);
    expect(bloc.state.activeFilter, 'my_auctions');

    await bloc.close();
  });

  test('AuctionCancelRequested cancels then re-applies the my_auctions filter', () async {
    final fake = FakeAuctionsRemoteDataSource()
      ..myAuctions = [_sellerAuction(1, status: 'cancelled')];
    final bloc = _buildBloc(fake);
    // Seed state as if the seller was already on the "my auctions" tab.
    bloc.add(const AuctionsFilterChanged('my_auctions'));
    await bloc.stream.firstWhere((s) => s.status == AuctionsStatus.loaded);

    bloc.add(const AuctionCancelRequested(1));
    // Cancel triggers a follow-up AuctionsFilterChanged('my_auctions') fetch
    // — wait for that second load to land (isCancelling flips back to false
    // and the auctions list reflects the refetch).
    await bloc.stream.firstWhere((s) => !s.isCancelling);
    await Future<void>.delayed(Duration.zero);

    expect(fake.cancelAuctionCallCount, 1);
    expect(fake.lastCancelledAuctionId, 1);
    expect(bloc.state.cancelError, isNull);

    await bloc.close();
  });

  test('AuctionCloseRequested closes then reloads the item detail in place', () async {
    final closedItem = AuctionItemModel(
      id: 50,
      auctionId: 1,
      auctionTitle: 'Seller auction 1',
      status: 'sold',
      startingPrice: 100,
      currentPrice: 300,
      currency: 'EGP',
      isActive: false,
      bird: const AuctionBirdModel(
        id: 5,
        name: 'Rocky',
        ringNumber: 'EG-1',
        gender: 'male',
        colour: '',
        breed: '',
        notes: '',
        mediaUrls: [],
      ),
      winnerId: 9,
      winnerUsername: 'buyer_x',
    );
    final fake = FakeAuctionsRemoteDataSource()..itemDetail = closedItem;
    final bloc = _buildBloc(fake);

    bloc.add(const AuctionCloseRequested(1, itemId: 50, birdId: 5));
    await bloc.stream.firstWhere((s) => s.closeSucceeded);
    // AuctionItemDetailRequested is `add`-ed as a follow-up; wait for it.
    await bloc.stream.firstWhere((s) => s.selectedItemDetail != null);

    expect(fake.closeAuctionCallCount, 1);
    expect(fake.lastClosedAuctionId, 1);
    expect(bloc.state.selectedItemDetail!.isSold, isTrue);
    expect(bloc.state.selectedItemDetail!.winnerUsername, 'buyer_x');

    await bloc.close();
  });

  test('AuctionRaffleFulfillRequested stores the fulfilled raffle win', () async {
    final win = AuctionRaffleWinModel(
      id: 9,
      prizeType: 'free_shipping',
      created: DateTime.parse('2026-09-06T10:00:00Z'),
      fulfilledAt: DateTime.parse('2026-09-06T11:00:00Z'),
    );
    final fake = FakeAuctionsRemoteDataSource()..raffleWin = win;
    final bloc = _buildBloc(fake);

    bloc.add(const AuctionRaffleFulfillRequested(1));
    await bloc.stream.firstWhere((s) => s.fulfilledRaffleWin != null);

    expect(fake.fulfillRaffleCallCount, 1);
    expect(bloc.state.fulfilledRaffleWin!.id, 9);
    expect(bloc.state.fulfilledRaffleWin!.needsManualFulfillment, isFalse);
    expect(bloc.state.isFulfillingRaffle, isFalse);

    await bloc.close();
  });

  test('AuctionBidderChallengeSent (Bidder Duel) bumps challengeSentTick on success', () async {
    final fake = FakeAuctionsRemoteDataSource();
    final bloc = _buildBloc(fake);

    bloc.add(const AuctionBidderChallengeSent(itemId: 50, targetBidId: 2));
    await bloc.stream.firstWhere((s) => s.challengeSentTick > 0);

    expect(fake.challengeBidderCallCount, 1);
    expect(fake.lastChallengeTargetBidId, 2);
    expect(bloc.state.isChallengingBidder, isFalse);
    expect(bloc.state.challengeError, isNull);

    await bloc.close();
  });

  test('AuctionRivalPicked (Admin Target) bumps rivalPickedTick on success', () async {
    final fake = FakeAuctionsRemoteDataSource();
    final bloc = _buildBloc(fake);

    bloc.add(const AuctionRivalPicked(itemId: 50, targetBidId: 3));
    await bloc.stream.firstWhere((s) => s.rivalPickedTick > 0);

    expect(fake.pickRivalCallCount, 1);
    expect(fake.lastRivalTargetBidId, 3);
    expect(bloc.state.isPickingRival, isFalse);
    expect(bloc.state.pickRivalError, isNull);

    await bloc.close();
  });

  test('SellerTermCreateRequested appends the new term to sellerTerms', () async {
    final term = SellerTermModel(
      id: 1,
      title: 'Payment window',
      body: '48h to pay',
      isActive: true,
      created: DateTime.parse('2026-09-01T10:00:00Z'),
    );
    final fake = FakeAuctionsRemoteDataSource()..createdTerm = term;
    final bloc = _buildBloc(fake);

    bloc.add(const SellerTermCreateRequested(
      title: 'Payment window',
      body: '48h to pay',
    ));
    await bloc.stream.firstWhere((s) => s.sellerTerms.isNotEmpty);

    expect(bloc.state.sellerTerms.single.title, 'Payment window');
    expect(bloc.state.isManagingTerm, isFalse);

    await bloc.close();
  });
}
