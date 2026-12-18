import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../support/model/repositories/support_repository.dart';

enum ForgotPasswordStatus { loading, ready, unavailable }

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.loading,
    this.whatsappPhone,
  });

  final ForgotPasswordStatus status;
  final String? whatsappPhone;

  @override
  List<Object?> get props => [status, whatsappPhone];
}

/// Loads the company support number so a user who forgot the password can
/// reach the team on WhatsApp (there is no self-service reset yet).
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._supportRepository)
    : super(const ForgotPasswordState());

  final SupportRepository _supportRepository;

  Future<void> load() async {
    final result = await _supportRepository.fetchContact();
    result.fold(
      (_) => emit(
        const ForgotPasswordState(status: ForgotPasswordStatus.unavailable),
      ),
      (contact) {
        final phone = contact.phoneNumber;
        emit(
          phone == null || phone.trim().isEmpty
              ? const ForgotPasswordState(
                  status: ForgotPasswordStatus.unavailable,
                )
              : ForgotPasswordState(
                  status: ForgotPasswordStatus.ready,
                  whatsappPhone: phone,
                ),
        );
      },
    );
  }
}
