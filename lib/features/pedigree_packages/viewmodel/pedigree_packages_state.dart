import 'package:equatable/equatable.dart';

import '../model/pedigree_package_model.dart';

enum PedigreePackagesStatus { initial, loading, loaded, requesting, error }

class PedigreePackagesState extends Equatable {
  final PedigreePackagesStatus status;
  final List<PedigreePackageModel> packages;
  final ActivePedigreePackageModel? activePackage;
  final PendingPedigreePackageModel? pendingPackage;
  final String? errorMessage;
  final String? requestError;
  final bool requestSuccess;

  const PedigreePackagesState({
    this.status = PedigreePackagesStatus.initial,
    this.packages = const [],
    this.activePackage,
    this.pendingPackage,
    this.errorMessage,
    this.requestError,
    this.requestSuccess = false,
  });

  PedigreePackagesState copyWith({
    PedigreePackagesStatus? status,
    List<PedigreePackageModel>? packages,
    ActivePedigreePackageModel? activePackage,
    bool clearActivePackage = false,
    PendingPedigreePackageModel? pendingPackage,
    bool clearPendingPackage = false,
    String? errorMessage,
    String? requestError,
    bool clearRequestError = false,
    bool? requestSuccess,
  }) {
    return PedigreePackagesState(
      status: status ?? this.status,
      packages: packages ?? this.packages,
      activePackage: clearActivePackage
          ? null
          : (activePackage ?? this.activePackage),
      pendingPackage: clearPendingPackage
          ? null
          : (pendingPackage ?? this.pendingPackage),
      errorMessage: errorMessage ?? this.errorMessage,
      requestError: clearRequestError
          ? null
          : (requestError ?? this.requestError),
      requestSuccess: requestSuccess ?? this.requestSuccess,
    );
  }

  @override
  List<Object?> get props => [
    status,
    packages,
    activePackage,
    pendingPackage,
    errorMessage,
    requestError,
    requestSuccess,
  ];
}
