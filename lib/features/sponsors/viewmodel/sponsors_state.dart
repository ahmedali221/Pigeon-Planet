part of 'sponsors_bloc.dart';

enum SponsorsStatus { initial, loading, loaded, error }

class SponsorsState extends Equatable {
  final SponsorsStatus status;
  final List<SponsorModel> sponsors;
  final String? errorMessage;

  const SponsorsState({
    this.status = SponsorsStatus.initial,
    this.sponsors = const [],
    this.errorMessage,
  });

  SponsorsState copyWith({
    SponsorsStatus? status,
    List<SponsorModel>? sponsors,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SponsorsState(
      status: status ?? this.status,
      sponsors: sponsors ?? this.sponsors,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, sponsors, errorMessage];
}
