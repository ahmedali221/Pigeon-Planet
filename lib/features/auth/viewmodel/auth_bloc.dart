import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/referral_link_service.dart';
import '../model/auth_repository.dart';
import '../model/user_model.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Extracts the session [UserModel] from any auth state that carries one
/// (including transient profile-switch states), or null when signed out.
UserModel? authStateUser(AuthState state) {
  if (state is AuthSuccess) return state.user;
  if (state is AuthSwitchingProfile) return state.user;
  if (state is AuthProfileSwitchFailure) return state.user;
  return null;
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc({required AuthRepository repository})
    : _repository = repository,
      super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthGuestLoginRequested>(_onGuestLogin);
    on<AuthRegisterPersonalRequested>(_onRegisterPersonal);
    on<AuthRegisterProviderRequested>(_onRegisterProvider);
    on<AuthSwitchProfileRequested>(_onSwitchProfile);
    on<AuthBecomeSellerRequested>(_onBecomeSeller);
    on<AuthProfileSwitchFailureAcknowledged>(
      _onProfileSwitchFailureAcknowledged,
    );
    on<AuthLogoutRequested>(_onLogout);
    on<AuthReset>(_onReset);
    on<AuthAvatarUpdated>(_onAvatarUpdated);
  }

  Future<void> _onCheck(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _repository.getStoredUser();
    result.fold(
      (_) => emit(const AuthInitial()),
      (user) =>
          user != null ? emit(AuthSuccess(user)) : emit(const AuthInitial()),
    );
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Bloc's default event transformer runs same-type events concurrently,
    // so a double-tap before the button's `isLoading` rebuild lands can
    // dispatch this event twice and fire two overlapping network calls.
    // Guard on the bloc's own state (set synchronously below) rather than
    // relying on widget rebuild timing.
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    final result = await _repository.login(
      phoneNumber: event.phoneNumber,
      password: event.password,
    );
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> _onGuestLogin(
    AuthGuestLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    final result = await _repository.loginAsGuest();
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> _onRegisterPersonal(
    AuthRegisterPersonalRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    final result = await _repository.registerPersonal(
      phoneNumber: event.phoneNumber,
      password: event.password,
      country: event.country,
      username: event.username,
      loftName: event.loftName,
      avatarPath: event.avatarPath,
      referralCode: event.referralCode,
    );
    result.fold((failure) => emit(AuthFailure(failure.message)), (user) {
      // The invite code was used (or deliberately cleared) on the form, so
      // the signed-in shell must not open the redeem screen for it again.
      ReferralLinkService.consume();
      emit(AuthSuccess(user));
    });
  }

  Future<void> _onRegisterProvider(
    AuthRegisterProviderRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    final result = await _repository.registerProvider(
      phoneNumber: event.phoneNumber,
      password: event.password,
      country: event.country,
      username: event.username,
      loftName: event.loftName,
      currency: event.currency,
      avatarPath: event.avatarPath,
      referralCode: event.referralCode,
    );
    result.fold((failure) => emit(AuthFailure(failure.message)), (user) {
      ReferralLinkService.consume();
      emit(AuthSuccess(user));
    });
  }

  Future<void> _onSwitchProfile(
    AuthSwitchProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthSwitchingProfile) return;

    UserModel? previous;
    if (state is AuthSuccess) {
      previous = (state as AuthSuccess).user;
    } else if (state is AuthProfileSwitchFailure) {
      previous = (state as AuthProfileSwitchFailure).user;
    }

    if (previous == null) return;
    final sessionUser = previous;

    emit(AuthSwitchingProfile(sessionUser));

    final result = event.profileId != null
        ? await _repository.switchProfileById(event.profileId!)
        : await _repository.switchProfile(event.newProfile!);

    result.fold(
      (failure) => emit(AuthProfileSwitchFailure(sessionUser, failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> _onBecomeSeller(
    AuthBecomeSellerRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthSwitchingProfile) return;

    UserModel? previous;
    if (state is AuthSuccess) {
      previous = (state as AuthSuccess).user;
    } else if (state is AuthProfileSwitchFailure) {
      previous = (state as AuthProfileSwitchFailure).user;
    }
    if (previous == null) return;
    final sessionUser = previous;

    emit(AuthSwitchingProfile(sessionUser));

    // `switchProfile('Seller')` hits POST /auth/switch-profile/ with
    // create_if_missing=True — the backend (switch_user_profile in
    // apps/authentication/services.py) already reuses an existing seller
    // profile if one exists, and only auto-creates one (mirroring the
    // customer profile's country/currency/loft_name) the very first time.
    // A separate createSellerProfile() call here used to run unconditionally
    // before this, which force-created a brand-new duplicate SellerProfile
    // room on every single customer->seller toggle — surfaced as "a room
    // with this name already exists" once room-nickname uniqueness was
    // enforced, since the new room's default nickname (the account
    // username) collided with the seller's existing room.
    final switchResult = await _repository.switchProfile('Seller');
    switchResult.fold(
      (failure) => emit(AuthProfileSwitchFailure(sessionUser, failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  void _onProfileSwitchFailureAcknowledged(
    AuthProfileSwitchFailureAcknowledged event,
    Emitter<AuthState> emit,
  ) {
    if (state is AuthProfileSwitchFailure) {
      emit(AuthSuccess((state as AuthProfileSwitchFailure).user));
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.logout();
    emit(const AuthInitial());
  }

  void _onReset(AuthReset event, Emitter<AuthState> emit) =>
      emit(const AuthInitial());

  void _onAvatarUpdated(AuthAvatarUpdated event, Emitter<AuthState> emit) {
    final current = state;
    if (current is AuthSuccess) {
      emit(AuthSuccess(current.user.copyWith(avatarUrl: event.avatarUrl)));
    }
  }
}
