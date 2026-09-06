// Seller-side entry-deposit (عربون) review flow through AuctionWinsBloc:
// approving/rejecting a winner's deposit proof, including the deadline
// fields the seller needs to see (deposit_due_at / final_payment_due_at)
// and that a reject reason is forwarded.
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/error/exceptions.dart';
import 'package:pigeon_planet/features/auctions/model/auction_bird_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_item_model.dart';
import 'package:pigeon_planet/features/auctions/model/auctions_repository_impl.dart';
import 'package:pigeon_planet/features/auctions/model/deposit_proof_model.dart';
import 'package:pigeon_planet/features/auctions/viewmodel/auction_wins_bloc.dart';

import 'auctions_fake_datasource.dart';

const _bird = AuctionBirdModel(
  id: 5,
  name: 'Rocky',
  ringNumber: 'EG-1',
  gender: 'male',
  colour: '',
  breed: '',
  notes: '',
  mediaUrls: [],
);

AuctionItemModel _itemWithProof(String proofStatus) => AuctionItemModel(
      id: 60,
      auctionId: 1,
      auctionTitle: 'Conditional auction',
      status: 'awaiting_deposit',
      startingPrice: 100,
      currentPrice: 300,
      currency: 'EGP',
      isActive: false,
      bird: _bird,
      winnerId: 9,
      winnerUsername: 'buyer_x',
      isConditional: true,
      depositDueAt: DateTime.parse('2026-09-10T10:00:00Z'),
      finalPaymentDueAt: DateTime.parse('2026-09-20T10:00:00Z'),
      depositProof: DepositProofModel(
        id: 30,
        itemId: 60,
        bidderId: 9,
        bidderUsername: 'buyer_x',
        paymentMethod: 'instapay',
        proofUrl: 'https://cdn/proof.png',
        status: proofStatus,
      ),
    );

void main() {
  test('DepositApproveRequested approves then reloads the item with deadline fields intact', () async {
    final approvedProof = DepositProofModel(
      id: 30,
      itemId: 60,
      bidderId: 9,
      bidderUsername: 'buyer_x',
      paymentMethod: 'instapay',
      proofUrl: 'https://cdn/proof.png',
      status: 'approved',
    );
    final fake = FakeAuctionsRemoteDataSource()
      ..approvedDepositProof = approvedProof
      ..itemDetailProvider = (_) => _itemWithProof('approved');
    final bloc = AuctionWinsBloc(repository: AuctionsRepositoryImpl(fake));

    bloc.add(const DepositApproveRequested(proofId: 30, itemId: 60));
    await bloc.stream.firstWhere((s) => s.reviewCompleted);
    // The reload (AuctionWinLoadRequested) is `add`-ed as a follow-up.
    await bloc.stream.firstWhere((s) => s.item != null);

    expect(fake.approveDepositCallCount, 1);
    expect(fake.lastApprovedProofId, 30);
    expect(bloc.state.isReviewing, isFalse);
    expect(bloc.state.reviewError, isNull);
    expect(bloc.state.item!.depositProof!.isApproved, isTrue);
    expect(bloc.state.item!.depositDueAt, DateTime.parse('2026-09-10T10:00:00Z'));
    expect(bloc.state.item!.finalPaymentDueAt, DateTime.parse('2026-09-20T10:00:00Z'));

    await bloc.close();
  });

  test('DepositRejectRequested forwards the reason and reflects rejected status after reload', () async {
    final rejectedProof = DepositProofModel(
      id: 30,
      itemId: 60,
      bidderId: 9,
      bidderUsername: 'buyer_x',
      paymentMethod: 'instapay',
      proofUrl: 'https://cdn/proof.png',
      status: 'rejected',
      rejectionReason: 'Amount does not match',
    );
    final fake = FakeAuctionsRemoteDataSource()
      ..rejectedDepositProof = rejectedProof
      ..itemDetailProvider = (_) => _itemWithProof('rejected');
    final bloc = AuctionWinsBloc(repository: AuctionsRepositoryImpl(fake));

    bloc.add(const DepositRejectRequested(
      proofId: 30,
      itemId: 60,
      reason: 'Amount does not match',
    ));
    await bloc.stream.firstWhere((s) => s.reviewCompleted);
    await bloc.stream.firstWhere((s) => s.item != null);

    expect(fake.rejectDepositCallCount, 1);
    expect(fake.lastRejectedProofId, 30);
    expect(fake.lastRejectReason, 'Amount does not match');
    expect(bloc.state.item!.depositProof!.isRejected, isTrue);

    await bloc.close();
  });

  test('a failed approve surfaces reviewError and does not mark reviewCompleted', () async {
    final fake = FakeAuctionsRemoteDataSource()
      ..approveDepositError = const ForbiddenException('not the owner');
    final bloc = AuctionWinsBloc(repository: AuctionsRepositoryImpl(fake));

    bloc.add(const DepositApproveRequested(proofId: 99, itemId: 60));
    await bloc.stream.firstWhere((s) => !s.isReviewing);

    expect(bloc.state.reviewCompleted, isFalse);
    expect(bloc.state.reviewError, isNotNull);

    await bloc.close();
  });
}
