// Silent-auction owner visibility regression coverage.
//
// This app previously had a real bug where a seller's own silent auction
// hid bid data from the seller too (it should only be hidden from other
// bidders — see project_auctions_spec_compliance_fixes memory). These tests
// pin the rule that when the backend serializes an owner/manager view (all
// aggregate + per-bid fields populated, none suppressed to null), the model
// layer must surface every field rather than re-hiding it, and that
// AuctionDetailRequested/AuctionItemDetailRequested carry that data through
// the bloc into state untouched.
//
// The companion file test/auction_silent_privacy_models_test.dart covers
// the opposite side: a NON-owner viewing an active silent auction, where
// the backend nulls those same fields out and the model must preserve that
// as "unknown", not coerce it into a fake default.
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/auctions/model/auction_model.dart';
import 'package:pigeon_planet/features/auctions/model/auctions_repository_impl.dart';
import 'package:pigeon_planet/features/auctions/viewmodel/auctions_bloc.dart';

import 'auctions_fake_datasource.dart';

Map<String, dynamic> _ownerAuctionJson() => {
      'id': 100,
      'title': 'My silent auction',
      'description': '',
      'auction_type': 'single',
      'status': 'active',
      'start_time': '2026-09-01T10:00:00Z',
      'end_time': '2026-09-02T10:00:00Z',
      'min_bid_increment': '1.00',
      'currency': 'EGP',
      'bidding_mode': 'silent',
      'is_owner': true,
      // Owner/manager view: the backend does NOT suppress these for the
      // seller viewing their own silent auction.
      'current_price': '450.00',
      'bidders_count': 3,
      'items': [
        {
          'id': 200,
          'auction_id': 100,
          'auction_title': 'My silent auction',
          'status': 'active',
          'starting_price': '100.00',
          'current_price': '450.00',
          'has_bids': true,
          'currency': 'EGP',
          'is_active': true,
          'bird': {'id': 5, 'name': 'Rocky', 'ring_number': 'EG-1', 'colour': '', 'breed': '', 'notes': ''},
          'bids': [
            {
              'id': 1,
              'bidder': 9,
              'bidder_username': 'buyer_x',
              'amount': '450.00',
              'currency': 'EGP',
              'created': '2026-09-01T12:00:00Z',
              'is_winning_bid': true,
            },
            {
              'id': 2,
              'bidder': 10,
              'bidder_username': 'buyer_y',
              'amount': '400.00',
              'currency': 'EGP',
              'created': '2026-09-01T11:00:00Z',
              'is_winning_bid': false,
            },
          ],
        },
      ],
    };

void main() {
  group('owner/seller view of their own silent auction — model layer', () {
    test('AuctionModel keeps aggregate price and bidder count populated for the owner', () {
      final auction = AuctionModel.fromJson(_ownerAuctionJson());

      expect(auction.isOwner, isTrue);
      expect(auction.isSilent, isTrue);
      expect(auction.currentPrice, 450.0);
      expect(auction.biddersCount, 3);
    });

    test('AuctionItemModel/BidModel keep full per-bidder identity for the owner', () {
      final auction = AuctionModel.fromJson(_ownerAuctionJson());
      final item = auction.items.single;

      expect(item.currentPrice, 450.0);
      expect(item.hasBids, isTrue);
      expect(item.bids, hasLength(2));

      final winning = item.bids.firstWhere((b) => b.isWinningBid == true);
      expect(winning.bidderUsername, 'buyer_x');
      expect(winning.amount, 450.0);

      final losing = item.bids.firstWhere((b) => b.isWinningBid == false);
      expect(losing.bidderUsername, 'buyer_y');
    });
  });

  group('owner/seller view of their own silent auction — bloc layer', () {
    test('AuctionDetailRequested surfaces owner-visible bid data through state untouched', () async {
      final auctionJson = _ownerAuctionJson();
      final auction = AuctionModel.fromJson(auctionJson);
      final firstItemBids = auction.items.single.bids;

      final fake = FakeAuctionsRemoteDataSource()
        ..auctionDetail = auction
        ..itemBids = firstItemBids;
      final bloc = AuctionsBloc(
        repository: AuctionsRepositoryImpl(fake),
        racesRepository: FakeRacesRepository(),
        favoritesRepository: FakeFavoritesRepository(),
      );

      bloc.add(const AuctionDetailRequested(100));
      await bloc.stream.firstWhere(
        (s) => s.status == AuctionsStatus.detail,
      );

      expect(bloc.state.selectedAuction!.isOwner, isTrue);
      expect(bloc.state.selectedAuction!.currentPrice, 450.0);
      expect(bloc.state.bids, hasLength(2));
      expect(
        bloc.state.bids.map((b) => b.bidderUsername).toSet(),
        {'buyer_x', 'buyer_y'},
      );
      // None of the per-bid winning flags should have been collapsed to
      // null on the way through the bloc — that would reintroduce the
      // "owner can't see who's winning their own silent auction" bug.
      expect(bloc.state.bids.every((b) => b.isWinningBid != null), isTrue);

      await bloc.close();
    });
  });

  group('regression: non-owner still sees the hidden aggregate as null', () {
    test('same shape, is_owner false and fields nulled by the backend', () {
      final original = _ownerAuctionJson();
      final originalItem = (original['items'] as List).first as Map<String, dynamic>;
      // Rebuild with explicit Map<String, dynamic> typing — the source
      // literal's map is inferred with a non-nullable value type, so
      // mutating a null into it directly throws at runtime.
      final json = <String, dynamic>{
        ...original,
        'is_owner': false,
        'current_price': null,
        'bidders_count': null,
        'items': [
          <String, dynamic>{
            ...originalItem,
            'current_price': null,
            'has_bids': null,
          },
        ],
      };

      final auction = AuctionModel.fromJson(json);
      final item = auction.items.single;

      expect(auction.isOwner, isFalse);
      expect(auction.currentPrice, isNull);
      expect(auction.biddersCount, isNull);
      expect(item.currentPrice, isNull);
      expect(item.hasBids, isNull);
    });
  });
}
