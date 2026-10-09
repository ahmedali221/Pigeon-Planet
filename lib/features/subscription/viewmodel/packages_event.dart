import 'package:file_picker/file_picker.dart';

abstract class PackagesEvent {}

class PackagesLoadRequested extends PackagesEvent {}

class PackageRequestSubmitted extends PackagesEvent {
  final int packageId;
  final PlatformFile? proofFile;
  final bool usePoints;
  final int? promotionGrantId;
  PackageRequestSubmitted(
    this.packageId, {
    this.proofFile,
    this.usePoints = false,
    this.promotionGrantId,
  });
}

class PackageCancelRequested extends PackagesEvent {
  final int packageId;
  PackageCancelRequested(this.packageId);
}
