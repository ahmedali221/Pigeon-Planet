import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/referrals_repository.dart';

enum InviterLookup { idle, checking, found, notFound }

class ReferralInviterState extends Equatable {
  final InviterLookup status;
  final String? inviterName;

  const ReferralInviterState({
    this.status = InviterLookup.idle,
    this.inviterName,
  });

  @override
  List<Object?> get props => [status, inviterName];
}

/// "Invited by …" hint under the invite-code box on the sign-up forms. A failed
/// lookup just shows nothing: the server checks the code again on sign-up.
class ReferralInviterCubit extends Cubit<ReferralInviterState> {
  final ReferralsRepository _repository;
  String? _latest;

  ReferralInviterCubit({required ReferralsRepository repository})
    : _repository = repository,
      super(const ReferralInviterState());

  void clear() {
    _latest = null;
    emit(const ReferralInviterState());
  }

  Future<void> check(String code) async {
    _latest = code;
    emit(const ReferralInviterState(status: InviterLookup.checking));
    final result = await _repository.findInviterName(code);
    // A newer code was typed meanwhile, or the field was left.
    if (isClosed || _latest != code) return;
    result.fold(
      (_) => emit(const ReferralInviterState()),
      (name) => emit(
        name == null
            ? const ReferralInviterState(status: InviterLookup.notFound)
            : ReferralInviterState(
                status: InviterLookup.found,
                inviterName: name,
              ),
      ),
    );
  }
}
