import '../model/support_contact_model.dart';

enum SupportStatus { initial, loading, loaded, submitting, submitted, error }

class SupportState {
  final SupportStatus status;
  final SupportContactModel? contact;
  final String? errorMessage;

  const SupportState({
    this.status = SupportStatus.initial,
    this.contact,
    this.errorMessage,
  });

  SupportState copyWith({
    SupportStatus? status,
    SupportContactModel? contact,
    String? errorMessage,
    bool clearError = false,
    bool clearSubmitted = false,
  }) {
    return SupportState(
      status: clearSubmitted && status == null
          ? SupportStatus.loaded
          : (status ?? this.status),
      contact: contact ?? this.contact,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
