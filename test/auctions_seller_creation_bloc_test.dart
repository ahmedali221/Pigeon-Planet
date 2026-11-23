// Seller auction-creation flow through AuctionsBloc — verifies the exact
// payload the seller built (regular / silent / raffle-enabled) reaches the
// datasource unchanged, and that a failed creation rolls back only the
// auction-bird IDs owned by this submission.
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/exceptions.dart';
import 'package:pigeon_planet/features/auctions/model/auction_bird_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_create_payload.dart';
import 'package:pigeon_planet/features/auctions/model/auction_model.dart';
import 'package:pigeon_planet/features/auctions/model/auctions_repository_impl.dart';
import 'package:pigeon_planet/features/auctions/viewmodel/auctions_bloc.dart';

import 'auctions_fake_datasource.dart';

AuctionModel _auction({
  required int id,
  String biddingMode = 'open',
  bool raffleEnabled = false,
  String rafflePrizeType = '',
}) => AuctionModel(
      id: id,
      title: 'Created auction',
      description: 'desc',
      auctionType: 'single',
      auctionTypeDisplay: 'Single',
      biddingMode: biddingMode,
      status: 'upcoming',
      sellerNickname: 'seller_1',
      startTime: DateTime.parse('2026-09-10T10:00:00Z'),
      endTime: DateTime.parse('2026-09-11T10:00:00Z'),
      isActive: false,
      isEnded: false,
      minBidIncrement: 5.0,
      currency: 'EGP',
      isOwner: true,
      raffleEnabled: raffleEnabled,
      rafflePrizeType: rafflePrizeType,
    );

AuctionsBloc _buildBloc(FakeAuctionsRemoteDataSource fake) => AuctionsBloc(
      repository: AuctionsRepositoryImpl(fake),
      racesRepository: FakeRacesRepository(),
      favoritesRepository: FakeFavoritesRepository(),
    );

void main() {
  group('AuctionCreateRequested — payload building per auction type', () {
    test('regular single auction: payload reaches datasource unchanged', () async {
      final fake = FakeAuctionsRemoteDataSource()
        ..createdAuction = _auction(id: 1);
      final bloc = _buildBloc(fake);

      final payload = AuctionCreatePayload(
        title: 'Regular auction',
        description: 'desc',
        auctionType: 'single',
        startTime: '2026-09-10T10:00:00Z',
        endTime: '2026-09-11T10:00:00Z',
        minBidIncrement: '5.00',
        items: const [
          AuctionItemInput(birdId: 10, startingPrice: '100.00'),
        ],
      );

      bloc.add(AuctionCreateRequested(payload));
      await bloc.stream.firstWhere((s) => s.createdAuction != null);

      expect(fake.lastCreatePayload, same(payload));
      expect(fake.lastCreatePayload!.biddingMode, 'open');
      expect(fake.lastCreatePayload!.raffleEnabled, isFalse);
      expect(bloc.state.createdAuction!.id, 1);
      expect(bloc.state.isCreating, isFalse);
      expect(bloc.state.createError, isNull);

      await bloc.close();
    });

    test('silent auction: bidding_mode and reserve price are forwarded as-is', () async {
      final fake = FakeAuctionsRemoteDataSource()
        ..createdAuction = _auction(id: 2, biddingMode: 'silent');
      final bloc = _buildBloc(fake);

      final payload = AuctionCreatePayload(
        title: 'Silent auction',
        description: 'desc',
        auctionType: 'single',
        startTime: '2026-09-10T10:00:00Z',
        endTime: '2026-09-11T10:00:00Z',
        minBidIncrement: '5.00',
        biddingMode: 'silent',
        items: const [
          AuctionItemInput(
            birdId: 11,
            startingPrice: '150.00',
            silentReservePrice: '300.00',
          ),
        ],
      );

      bloc.add(AuctionCreateRequested(payload));
      await bloc.stream.firstWhere((s) => s.createdAuction != null);

      expect(fake.lastCreatePayload!.biddingMode, 'silent');
      expect(fake.lastCreatePayload!.items.single.silentReservePrice, '300.00');
      expect(bloc.state.createdAuction!.biddingMode, 'silent');
      expect(bloc.state.createdAuction!.isSilent, isTrue);

      await bloc.close();
    });

    test('raffle-enabled auction: raffle flag/prize type forwarded and reflected in state', () async {
      final fake = FakeAuctionsRemoteDataSource()
        ..createdAuction = _auction(
          id: 3,
          raffleEnabled: true,
          rafflePrizeType: 'discount_next_auction',
        );
      final bloc = _buildBloc(fake);

      final payload = AuctionCreatePayload(
        title: 'Raffle auction',
        description: 'desc',
        auctionType: 'single',
        startTime: '2026-09-10T10:00:00Z',
        endTime: '2026-09-11T10:00:00Z',
        minBidIncrement: '5.00',
        raffleEnabled: true,
        rafflePrizeType: 'discount_next_auction',
        items: const [
          AuctionItemInput(birdId: 12, startingPrice: '80.00'),
        ],
      );

      bloc.add(AuctionCreateRequested(payload));
      await bloc.stream.firstWhere((s) => s.createdAuction != null);

      expect(fake.lastCreatePayload!.raffleEnabled, isTrue);
      expect(fake.lastCreatePayload!.rafflePrizeType, 'discount_next_auction');
      expect(bloc.state.createdAuction!.raffleEnabled, isTrue);
      expect(bloc.state.createdAuction!.rafflePrizeType, 'discount_next_auction');

      await bloc.close();
    });
  });

  group('AuctionCreateRequested — failure rollback', () {
    test('failed creation deletes only the rollback bird IDs from this submission', () async {
      final fake = FakeAuctionsRemoteDataSource()
        ..createAuctionError = const ValidationException(
          'invalid',
          errors: {},
        );
      final bloc = _buildBloc(fake);

      final payload = AuctionCreatePayload(
        title: 'Doomed auction',
        description: 'desc',
        auctionType: 'single',
        startTime: '2026-09-10T10:00:00Z',
        endTime: '2026-09-11T10:00:00Z',
        minBidIncrement: '5.00',
        items: const [
          AuctionItemInput(birdId: 20, startingPrice: '50.00'),
        ],
      );

      bloc.add(AuctionCreateRequested(payload, rollbackBirdIds: const {20, 21}));
      await bloc.stream.firstWhere((s) => s.createError != null);

      expect(fake.deletedAuctionBirdIds.toSet(), {20, 21});
      expect(bloc.state.createdAuction, isNull);
      expect(bloc.state.isCreating, isFalse);

      await bloc.close();
    });
  });

  group('AuctionBirdCreateRequested — retry with the same bird', () {
    test('re-saving a bird that returns the same id still emits it again', () async {
      const bird = AuctionBirdModel(
        id: 154,
        name: 'Retry bird',
        ringNumber: 'AUC-80-08',
        gender: 'male',
        colour: '',
        breed: '',
        notes: '',
        mediaUrls: ['https://example.com/b.jpg'],
      );
      final fake = FakeAuctionsRemoteDataSource()..createdBird = bird;
      final bloc = _buildBloc(fake);

      // First submission: bird saved, then the auction create failed.
      bloc.add(const AuctionBirdCreateRequested({'ring_number': 'AUC-80-08'}));
      await bloc.stream.firstWhere(
        (s) => !s.isCreatingBird && s.createdBird?.id == 154,
      );

      // Retry: the page waits for createdBird to (re)appear after being
      // cleared — the same id must not be swallowed as "no change".
      final seen = <int?>[];
      final sub = bloc.stream.listen((s) => seen.add(s.createdBird?.id));
      bloc.add(const AuctionBirdCreateRequested({'ring_number': 'AUC-80-08'}));
      await bloc.stream.firstWhere(
        (s) => !s.isCreatingBird && s.createdBird?.id == 154,
      );
      await sub.cancel();

      expect(seen, containsAllInOrder([null, 154]));
      expect(bloc.state.auctionBirds.where((b) => b.id == 154).length, 1);

      await bloc.close();
    });
  });
}
