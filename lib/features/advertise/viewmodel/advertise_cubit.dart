import 'package:flutter_bloc/flutter_bloc.dart';

import '../../support/model/repositories/support_repository.dart';
import '../model/repositories/advertise_repository.dart';
import 'advertise_state.dart';

class AdvertiseCubit extends Cubit<AdvertiseState> {
  final AdvertiseRepository _repository;
  final SupportRepository _supportRepository;

  AdvertiseCubit({
    required AdvertiseRepository repository,
    required SupportRepository supportRepository,
  }) : _repository = repository,
       _supportRepository = supportRepository,
       super(const AdvertiseState());

  /// Loads the company's WhatsApp number (same contact number Support
  /// uses) so the sheet can offer a direct `wa.me` chat alongside the
  /// in-app inquiry form.
  Future<void> loadWhatsappContact() async {
    final result = await _supportRepository.fetchContact();
    result.fold(
      (_) => null,
      (contact) => emit(state.copyWith(whatsappPhone: contact.phoneNumber)),
    );
  }

  Future<void> submitInquiry({
    required String title,
    required String description,
  }) async {
    emit(state.copyWith(status: AdvertiseStatus.submitting, clearError: true));
    final result = await _repository.submitInquiry(
      title: title,
      description: description,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AdvertiseStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(status: AdvertiseStatus.submitted)),
    );
  }

  void reset() => emit(const AdvertiseState());
}
