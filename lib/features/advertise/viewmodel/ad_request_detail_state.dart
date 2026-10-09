import '../model/ad_request_model.dart';

enum AdRequestDetailStatus { loading, loaded, sending, error }

class AdRequestDetailState {
  final AdRequestDetailStatus status;
  final AdRequestModel? adRequest;
  final String? errorMessage;

  const AdRequestDetailState({
    this.status = AdRequestDetailStatus.loading,
    this.adRequest,
    this.errorMessage,
  });

  AdRequestDetailState copyWith({
    AdRequestDetailStatus? status,
    AdRequestModel? adRequest,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AdRequestDetailState(
      status: status ?? this.status,
      adRequest: adRequest ?? this.adRequest,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
