enum AdvertiseStatus { idle, submitting, submitted, error }

class AdvertiseState {
  final AdvertiseStatus status;
  final String? errorMessage;
  final String? whatsappPhone;

  const AdvertiseState({
    this.status = AdvertiseStatus.idle,
    this.errorMessage,
    this.whatsappPhone,
  });

  AdvertiseState copyWith({
    AdvertiseStatus? status,
    String? errorMessage,
    String? whatsappPhone,
    bool clearError = false,
  }) {
    return AdvertiseState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      whatsappPhone: whatsappPhone ?? this.whatsappPhone,
    );
  }
}
