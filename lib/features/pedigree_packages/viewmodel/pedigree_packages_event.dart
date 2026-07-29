import 'package:file_picker/file_picker.dart';

abstract class PedigreePackagesEvent {}

class PedigreePackagesLoadRequested extends PedigreePackagesEvent {}

class PedigreePackageRequestSubmitted extends PedigreePackagesEvent {
  final int packageId;
  final PlatformFile? proofFile;
  final bool usePoints;
  PedigreePackageRequestSubmitted(
    this.packageId, {
    this.proofFile,
    this.usePoints = false,
  });
}
