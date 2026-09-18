import 'package:equatable/equatable.dart';

import '../model/point_package_model.dart';

enum PointPurchasesStatus { initial, loading, loaded, requesting, error }

class PointPurchasesState extends Equatable {
  final PointPurchasesStatus status;
  final List<PointPackageModel> packages;
  final Map<String, String> paymentMethods;
  final List<PointPurchaseRequestModel> pendingRequests;
  final String? errorMessage;
  final String? requestError;
  final bool requestSuccess;

  const PointPurchasesState({
    this.status = PointPurchasesStatus.initial,
    this.packages = const [],
    this.paymentMethods = const {},
    this.pendingRequests = const [],
    this.errorMessage,
    this.requestError,
    this.requestSuccess = false,
  });

  PointPurchasesState copyWith({
    PointPurchasesStatus? status,
    List<PointPackageModel>? packages,
    Map<String, String>? paymentMethods,
    List<PointPurchaseRequestModel>? pendingRequests,
    String? errorMessage,
    String? requestError,
    bool clearRequestError = false,
    bool? requestSuccess,
  }) {
    return PointPurchasesState(
      status: status ?? this.status,
      packages: packages ?? this.packages,
      paymentMethods: paymentMethods ?? this.paymentMethods,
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
        paymentMethods,
        pendingRequests,
        errorMessage,
        requestError,
        requestSuccess,
      ];
}
