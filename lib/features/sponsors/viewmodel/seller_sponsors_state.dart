part of 'seller_sponsors_bloc.dart';

enum SellerSponsorsStatus { initial, loading, loaded, error }

class SellerSponsorsState extends Equatable {
  final SellerSponsorsStatus status;
  final List<SellerSponsorModel> sponsors;
  final Set<int> updatingIds;
  final String? errorMessage;

  const SellerSponsorsState({
    this.status = SellerSponsorsStatus.initial,
    this.sponsors = const [],
    this.updatingIds = const {},
    this.errorMessage,
  });

  SellerSponsorsState copyWith({
    SellerSponsorsStatus? status,
    List<SellerSponsorModel>? sponsors,
    Set<int>? updatingIds,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SellerSponsorsState(
      status: status ?? this.status,
      sponsors: sponsors ?? this.sponsors,
      updatingIds: updatingIds ?? this.updatingIds,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, sponsors, updatingIds, errorMessage];
}
