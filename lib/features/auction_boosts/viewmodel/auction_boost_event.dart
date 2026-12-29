import 'package:file_picker/file_picker.dart';

abstract class AuctionBoostEvent {}

class AuctionBoostPlansLoadRequested extends AuctionBoostEvent {
  final int auctionId;
  AuctionBoostPlansLoadRequested(this.auctionId);
}

class AuctionBoostPurchaseSubmitted extends AuctionBoostEvent {
  final int auctionId;
  final int planId;
  final PlatformFile proofFile;
  final String? paymentMethod;
  final int? promotionGrantId;

  AuctionBoostPurchaseSubmitted({
    required this.auctionId,
    required this.planId,
    required this.proofFile,
    this.paymentMethod,
    this.promotionGrantId,
  });
}
