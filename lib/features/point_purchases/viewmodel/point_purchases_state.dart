import 'package:equatable/equatable.dart';

import '../model/point_package_model.dart';

enum PointPurchasesStatus { initial, loading, loaded, requesting, error }

class PointPurchasesState extends Equatable {
  final PointPurchasesStatus status;
  final List<PointPackageModel> packages;
  final List<PointPurchaseRequestModel> pendingRequests;
  final String? errorMessage;
  final String? requestError;
  final bool requestSuccess;

  const PointPurchasesState({
    this.status = PointPurchasesStatus.initial,
    this.packages = const [],
    this.pendingRequests = const [],
    this.errorMessage,
    this.requestError,
    this.requestSuccess = false,
  });

  PointPurchasesState copyWith({
    PointPurchasesStatus? status,
    List<PointPackageModel>? packages,
    List<PointPurchaseRequestModel>? pendingRequests,
    String? errorMessage,
    String? requestError,
    bool clearRequestError = false,
    bool? requestSuccess,
  }) {
    return PointPurchasesState(
      status: status ?? this.status,
      packages: packages ?? this.packages,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      errorMessage: errorMessage ?? this.errorMessage,
      requestError: clearRequestError ? null : (requestError ?? this.requestError),
      requestSuccess: requestSuccess ?? this.requestSuccess,
    );
  }

  @override
  List<Object?> get props => [
        status,
        packages,
        pendingRequests,
        errorMessage,
        requestError,
        requestSuccess,
      ];
}
