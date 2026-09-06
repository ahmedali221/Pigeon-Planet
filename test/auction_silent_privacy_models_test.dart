import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/auctions/model/auction_item_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_model.dart';
import 'package:pigeon_planet/features/auctions/model/bid_model.dart';

void main() {
  test('active silent auction preserves hidden aggregate values as null', () {
    final auction = AuctionModel.fromJson({
      'id': 1,
      'title': 'Private auction',
      'description': '',
      'auction_type': 'single',
      'status': 'active',
      'start_time': '2026-09-01T10:00:00Z',
      'end_time': '2026-09-02T10:00:00Z',
      'min_bid_increment': '1.00',
      'currency': 'EGP',
      'bidding_mode': 'silent',
      'current_price': null,
      'bidders_count': null,
    });

    expect(auction.isSilent, isTrue);
    expect(auction.currentPrice, isNull);
    expect(auction.biddersCount, isNull);
  });

  test('active silent item does not turn hidden price or bid presence into facts', () {
    final item = AuctionItemModel.fromJson({
      'id': 2,
      'auction_id': 1,
      'auction_title': 'Private auction',
      'status': 'active',
      'starting_price': '100.00',
      'current_price': null,
      'has_bids': null,
      'currency': 'EGP',
      'is_active': true,
      'bird': {'id': 3},
    });

    expect(item.currentPrice, isNull);
    expect(item.hasBids, isNull);
    expect(item.minNextBid(isSilent: true, minBidIncrement: 5), 100);
  });

  test('null winning state remains unknown instead of becoming a loss', () {
    final bid = BidModel.fromJson({
      'id': 4,
      'amount': '150.00',
      'currency': 'EGP',
      'created': '2026-09-01T10:00:00Z',
      'is_winning_bid': null,
    });

    expect(bid.isWinningBid, isNull);
  });
}
