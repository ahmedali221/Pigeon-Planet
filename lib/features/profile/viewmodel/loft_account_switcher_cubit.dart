import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/viewmodel/auth_bloc.dart';
import '../model/profile_model.dart';
import '../model/profile_repository.dart';

class LoftSwitcherState extends Equatable {
  final List<ProfileModel> accounts;
  final int currentIndex; // -1 when not resolved yet (or nothing to resolve)
  final bool isLoading;

  const LoftSwitcherState({
    this.accounts = const [],
    this.currentIndex = -1,
    this.isLoading = false,
  });

  ProfileModel? get currentAccount =>
      (currentIndex >= 0 && currentIndex < accounts.length)
      ? accounts[currentIndex]
      : null;

  /// Whether there's more than one linked Loft account to step between.
  bool get canSwitch => accounts.length > 1;

  LoftSwitcherState copyWith({
    List<ProfileModel>? accounts,
    int? currentIndex,
    bool? isLoading,
  }) => LoftSwitcherState(
    accounts: accounts ?? this.accounts,
    currentIndex: currentIndex ?? this.currentIndex,
    isLoading: isLoading ?? this.isLoading,
  );

  @override
  List<Object?> get props => [accounts, currentIndex, isLoading];
}

/// Drives the inline Loft-account switcher ([LoftAccountSwitcherBar]):
/// tracks every profile linked to the signed-in account — the single
/// Customer Loft (if any) plus every Seller room (if any; see the
/// multi-room seller system) — and which one is currently active, so
/// prev/next arrows can step through them.
///
/// Switching itself is NOT reimplemented here: [next]/[previous] dispatch
/// the very same [AuthSwitchProfileRequested] event the full-page
/// [ProfileSwitcherPage] already uses to move between seller rooms, so
/// both controls drive one identical code path in [AuthBloc] — this cubit
/// only decides *which* profile is next/previous and *whether* there's
/// more than one to step to.
class LoftAccountSwitcherCubit extends Cubit<LoftSwitcherState> {
  final ProfileRepository _repository;
  final AuthBloc _authBloc;
  late final StreamSubscription<AuthState> _authSub;

  // The cubit is a long-lived singleton, so it outlives a logout. Track whose
  // accounts the cached list belongs to: without it, signing in as a different
  // user kept showing (or hiding) the previous user's Loft switcher.
  int? _userId;
  int _loadGeneration = 0;

  LoftAccountSwitcherCubit({
    required ProfileRepository repository,
    required AuthBloc authBloc,
  }) : _repository = repository,
       _authBloc = authBloc,
       super(const LoftSwitcherState()) {
    _userId = authStateUser(_authBloc.state)?.id;
    _load();
    _authSub = _authBloc.stream.listen((authState) {
      final user = authStateUser(authState);
      if (user == null) {
        if (authState is AuthInitial || authState is AuthFailure) {
          // Signed out: forget the previous user's linked accounts.
          _userId = null;
          _loadGeneration++;
          if (state != const LoftSwitcherState()) {
            emit(const LoftSwitcherState());
          }
        }
        return;
      }
      if (authState is! AuthSuccess) return;
      if (_userId != user.id) {
        // A different user signed in: drop the old list and fetch theirs.
        _userId = user.id;
        _loadGeneration++;
        emit(const LoftSwitcherState());
        _load();
        return;
      }
      final idx = _resolveIndex(state.accounts);
      if (idx == -1) {
        // The active profile isn't in our cached list — e.g. this is the
        // very first switch to a just-auto-created Seller room
        // (AuthBecomeSellerRequested). Re-fetch instead of just failing to
        // resolve, so the new room joins the cycle immediately.
        _load();
      } else {
        emit(state.copyWith(currentIndex: idx));
      }
    });
  }

  /// Re-fetches the linked-account list (e.g. after creating/deleting a
  /// room through the full-page switcher).
  Future<void> refresh() => _load();

  Future<void> _load() async {
    if (state.isLoading) return;
    final generation = _loadGeneration;
    emit(state.copyWith(isLoading: true));
    final result = await _repository.fetchAllLoftAccounts();
    // A user change while this was in flight makes the result stale.
    if (generation != _loadGeneration || isClosed) return;
    result.fold(
      (_) => emit(state.copyWith(isLoading: false)),
      (accounts) => emit(
        state.copyWith(
          isLoading: false,
          accounts: accounts,
          currentIndex: _resolveIndex(accounts),
        ),
      ),
    );
  }

  int _resolveIndex(List<ProfileModel> accounts) {
    final user = authStateUser(_authBloc.state);
    if (user == null || accounts.isEmpty) return -1;
    if (user.isSeller) {
      // Match the room id carried by the fresh JWT first. The cached rows'
      // `is_active` flag is a snapshot from the last fetch (and defaults to
      // true when absent), so after a room-to-room switch it still points
      // at the old room — the bar kept showing the previous Loft, and the
      // next arrow tap re-switched to the room already active.
      final byId = accounts.indexWhere(
        (a) => a.isSeller && a.id == user.profileId,
      );
      if (byId != -1) return byId;
      return accounts.indexWhere((a) => a.isSeller && a.isActive);
    }
    return accounts.indexWhere((a) => !a.isSeller);
  }

  void next() => _step(1);

  void previous() => _step(-1);

  void _step(int delta) {
    final accounts = state.accounts;
    if (accounts.length <= 1) return;
    if (_authBloc.state is AuthSwitchingProfile) return;
    final from = state.currentIndex;
    if (from == -1) return;
    final target =
        accounts[(from + delta + accounts.length) % accounts.length];
    if (target.isSeller) {
      _authBloc.add(AuthSwitchProfileRequested(profileId: target.id));
    } else {
      _authBloc.add(const AuthSwitchProfileRequested(newProfile: 'Customer'));
    }
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    return super.close();
  }
}
