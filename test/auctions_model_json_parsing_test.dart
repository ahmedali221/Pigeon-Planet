// Model JSON parsing correctness for the auctions feature — backend
// snake_case field names must map to the right camelCase model fields,
// nullable/currency fields must survive parsing, and payload serialization
// must send exactly the keys the backend expects.
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/auctions/model/auction_bird_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_create_payload.dart';
import 'package:pigeon_planet/features/auctions/model/auction_model.dart';
import 'package:pigeon_planet/features/auctions/model/bid_model.dart';

void main() {
  group('AuctionModel.fromJson', () {
    Map<String, dynamic> baseJson({Map<String, dynamic> overrides = const {}}) => {
          'id': 42,
          'title': 'Champion pigeon auction',
          'description': 'desc',
          'auction_type': 'single',
          'auction_type_display': 'Single',
          'bidding_mode': 'open',
          'status': 'active',
          'status_display': 'Active',
          'seller_nickname': 'seller_1',
          'start_time': '2026-09-01T10:00:00Z',
          'end_time': '2026-09-05T10:00:00Z',
          'is_active': true,
          'is_ended': false,
          'min_bid_increment': '5.00',
          'current_price': '120.50',
          'currency': 'EGP',
          'is_owner': true,
          'deposit_required': true,
          'payment_deadline_days': 3,
          'target_amount': '500.00',
          'target_prize_type': 'discount',
          'raffle_enabled': true,
          'raffle_prize_type': 'discount_next_auction',
          ...overrides,
        };

    test('maps every seller-relevant snake_case field to its model field', () {
      final auction = AuctionModel.fromJson(baseJson());

      expect(auction.id, 42);
      expect(auction.auctionType, 'single');
      expect(auction.biddingMode, 'open');
      expect(auction.sellerNickname, 'seller_1');
      expect(auction.minBidIncrement, 5.0);
      expect(auction.currentPrice, 120.5);
      expect(auction.currency, 'EGP');
      expect(auction.isOwner, isTrue);
      expect(auction.depositRequired, isTrue);
      expect(auction.paymentDeadlineDays, 3);
      expect(auction.targetAmount, 500.0);
      expect(auction.targetPrizeType, 'discount');
      expect(auction.raffleEnabled, isTrue);
      expect(auction.rafflePrizeType, 'discount_next_auction');
    });

    test('current_price null is preserved as null, not coerced to 0', () {
      final auction = AuctionModel.fromJson(
        baseJson(overrides: {'current_price': null}),
      );
      expect(auction.currentPrice, isNull);
    });

    test('is_owner defaults to false when the key is absent', () {
      final json = baseJson()..remove('is_owner');
      final auction = AuctionModel.fromJson(json);
      expect(auction.isOwner, isFalse);
    });

    test('isSilent getter reflects bidding_mode == silent', () {
      final silent = AuctionModel.fromJson(
        baseJson(overrides: {'bidding_mode': 'silent'}),
      );
      final open = AuctionModel.fromJson(baseJson());
      expect(silent.isSilent, isTrue);
      expect(open.isSilent, isFalse);
    });

    test('seller_id falls back through seller_id -> seller -> owner chain', () {
      final viaSellerId = AuctionModel.fromJson(
        baseJson(overrides: {'seller_id': 7, 'owner': 9}),
      );
      expect(viaSellerId.sellerId, 7);

      final viaOwnerFallback = AuctionModel.fromJson(
        baseJson(overrides: {'owner': 9}),
      );
      expect(viaOwnerFallback.sellerId, 9);
      expect(viaOwnerFallback.owner, 9);
    });

    test('raffle_win nested object parses into AuctionRaffleWinModel', () {
      final auction = AuctionModel.fromJson(baseJson(overrides: {
        'raffle_win': {
          'id': 5,
          'prize_type': 'discount_next_auction',
          'winner_username': 'buyer_1',
          'created': '2026-09-06T10:00:00Z',
        },
      }));
      expect(auction.raffleWin, isNotNull);
      expect(auction.raffleWin!.id, 5);
      expect(auction.raffleWin!.winnerUsername, 'buyer_1');
    });
  });

  group('AuctionBirdModel.fromJson', () {
    test('maps ring_number/gender/colour and merges media image URLs', () {
      final bird = AuctionBirdModel.fromJson({
        'id': 1,
        'name': 'Rocky',
        'ring_number': 'EG-2024-0099',
        'gender': 'male',
        'colour': 'blue',
        'breed': 'racing',
        'notes': 'fast',
        'media_urls': ['https://cdn/1.jpg'],
        'media': [
          {'media_type': 'image', 'media_url': 'https://cdn/2.jpg'},
          {'media_type': 'video', 'media_url': 'https://cdn/vid.mp4'},
          // Duplicate of an already-present media_urls entry — must not
          // appear twice.
          {'media_type': 'image', 'media_url': 'https://cdn/1.jpg'},
        ],
      });

      expect(bird.ringNumber, 'EG-2024-0099');
      expect(bird.gender, 'male');
      expect(bird.mediaUrls, ['https://cdn/1.jpg', 'https://cdn/2.jpg']);
      expect(bird.videoUrl, 'https://cdn/vid.mp4');
      expect(bird.thumbnailUrl, 'https://cdn/1.jpg');
    });

    test('gender defaults to unspecified and approximate_price stays a string', () {
      final bird = AuctionBirdModel.fromJson({
        'id': 2,
        'name': 'Unnamed',
        'ring_number': '',
        'colour': '',
        'breed': '',
        'notes': '',
        'media_urls': [],
        'approximate_price': '250.00',
      });

      expect(bird.gender, 'unspecified');
      expect(bird.approximatePrice, '250.00');
    });
  });

  group('BidModel.fromJson', () {
    test('maps bidder identity fields and numeric amount', () {
      final bid = BidModel.fromJson({
        'id': 10,
        'bidder': 3,
        'bidder_username': 'buyer_a',
        'bidder_phone': '0100000000',
        'amount': '250.00',
        'currency': 'EGP',
        'bid_mode': 'conditional',
        'created': '2026-09-02T11:00:00Z',
        'is_winning_bid': true,
        'item': 7,
      });

      expect(bid.bidderUsername, 'buyer_a');
      expect(bid.amount, 250.0);
      expect(bid.bidMode, 'conditional');
      expect(bid.isWinningBid, isTrue);
      expect(bid.itemId, 7);
    });

    test('bid_mode defaults to instant when absent', () {
      final bid = BidModel.fromJson({
        'id': 11,
        'amount': '10.00',
        'currency': 'EGP',
        'created': '2026-09-02T11:00:00Z',
        'is_winning_bid': false,
      });
      expect(bid.bidMode, BidMode.instant);
    });
  });

  group('AuctionCreatePayload.toJson', () {
    AuctionItemInput regularItem() => const AuctionItemInput(
          birdId: 1,
          startingPrice: '100.00',
        );

    test('regular open single-item auction sends the expected minimal keys', () {
      final payload = AuctionCreatePayload(
        title: 'Regular auction',
        description: 'desc',
        auctionType: 'single',
        startTime: '2026-09-10T10:00:00Z',
        endTime: '2026-09-11T10:00:00Z',
        minBidIncrement: '5.00',
        items: [regularItem()],
      );

      final json = payload.toJson();

      expect(json['auction_type'], 'single');
      expect(json['bidding_mode'], 'open');
      expect(json['raffle_enabled'], isFalse);
      expect(json.containsKey('raffle_prize_type'), isFalse);
      expect(json['is_conditional'], isFalse);
      expect(json.containsKey('deposit_tiers'), isFalse);
      expect(json.containsKey('failure_policy'), isFalse);
      expect(json['items'], [
        {'bird_id': 1, 'starting_price': '100.00'},
      ]);
    });

    test('silent auction with a reserve price serializes bidding_mode and reserve', () {
      final payload = AuctionCreatePayload(
        title: 'Silent auction',
        description: 'desc',
        auctionType: 'single',
        startTime: '2026-09-10T10:00:00Z',
        endTime: '2026-09-11T10:00:00Z',
        minBidIncrement: '5.00',
        biddingMode: 'silent',
        items: [
          const AuctionItemInput(
            birdId: 2,
            startingPrice: '200.00',
            silentReservePrice: '350.00',
          ),
        ],
      );

      final json = payload.toJson();

      expect(json['bidding_mode'], 'silent');
      expect(json['items'], [
        {
          'bird_id': 2,
          'starting_price': '200.00',
          'silent_reserve_price': '350.00',
        },
      ]);
    });

    test('raffle-enabled conditional auction sends raffle + deposit-tier keys', () {
      final payload = AuctionCreatePayload(
        title: 'Raffle auction',
        description: 'desc',
        auctionType: 'single',
        startTime: '2026-09-10T10:00:00Z',
        endTime: '2026-09-11T10:00:00Z',
        minBidIncrement: '5.00',
        raffleEnabled: true,
        rafflePrizeType: 'discount_next_auction',
        isConditional: true,
        depositTiers: const [7, 14],
        failurePolicy: 'second_bidder',
        items: [regularItem()],
      );

      final json = payload.toJson();

      expect(json['raffle_enabled'], isTrue);
      expect(json['raffle_prize_type'], 'discount_next_auction');
      expect(json['is_conditional'], isTrue);
      expect(json['deposit_tiers'], [7, 14]);
      expect(json['failure_policy'], 'second_bidder');
    });

    test('raffle_prize_type is omitted when raffle is not enabled even if set', () {
      final payload = AuctionCreatePayload(
        title: 'Not really raffle',
        description: 'desc',
        auctionType: 'single',
        startTime: '2026-09-10T10:00:00Z',
        endTime: '2026-09-11T10:00:00Z',
        minBidIncrement: '5.00',
        rafflePrizeType: 'discount_next_auction', // stale/leftover value, should be dropped
        items: [regularItem()],
      );

      final json = payload.toJson();
      expect(json['raffle_enabled'], isFalse);
      expect(json.containsKey('raffle_prize_type'), isFalse);
    });
  });
}
