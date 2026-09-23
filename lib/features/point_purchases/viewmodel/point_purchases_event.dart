import 'package:file_picker/file_picker.dart';

abstract class PointPurchasesEvent {}

class PointPackagesLoadRequested extends PointPurchasesEvent {}

class PointPurchaseSubmitted extends PointPurchasesEvent {
  final int packageId;
  final PlatformFile proofFile;
  final String? buyerNote;
  final String? paymentMethod;
  final int? promotionGrantId;

  PointPurchaseSubmitted(
    this.packageId, {
    required this.proofFile,
    this.buyerNote,
    this.paymentMethod,
    this.promotionGrantId,
  });
}
