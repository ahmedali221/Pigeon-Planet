enum AdvertiseStatus { idle, submitting, submitted, error }

class AdvertiseState {
  final AdvertiseStatus status;
  final String? errorMessage;

  const AdvertiseState({
    this.status = AdvertiseStatus.idle,
    this.errorMessage,
  });

  AdvertiseState copyWith({
    AdvertiseStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AdvertiseState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
