import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/viewmodel/auth_bloc.dart';
import '../model/profile_repository.dart';

/// Tracks whether the active profile is still pending admin approval
/// (backend `Profile.activated == false`). Sourced once here — via
/// [ProfileRepository.getProfile], the same endpoint `ProfileBloc` already
/// uses — so any screen, not just Home, can gate its own UI without
/// re-fetching the profile itself (mirrors [DisplayNameCubit]).
///
/// Emits `true` when the active profile is pending approval, `false`
/// otherwise (including while unknown/loading, so nav/UI never appears
/// restricted before the first fetch resolves — the backend permission
/// layer is the real enforcement regardless).
class AccountActivationCubit extends Cubit<bool> {
  final ProfileRepository _repository;
  final AuthBloc _authBloc;
  late final StreamSubscription<AuthState> _authSub;
  String? _loadedKey;

  AccountActivationCubit({
    required ProfileRepository repository,
    required AuthBloc authBloc,
  }) : _repository = repository,
       _authBloc = authBloc,
       super(false) {
    _sync(authBloc.state);
    _authSub = authBloc.stream.listen(_sync);
  }

  void _sync(AuthState state) {
    final user = authStateUser(state);
    if (user == null) {
      _loadedKey = null;
      emit(false);
      return;
    }
    final profileType = user.isSeller ? 'Seller' : 'Customer';
    final key = '$profileType:${user.accessToken}';
    if (_loadedKey == key) return;
    _loadedKey = key;
    _fetch(profileType, key);
  }

  Future<void> _fetch(String profileType, String key) async {
    final result = await _repository.getProfile(profileType);
    if (isClosed || _loadedKey != key) return;
    result.fold((_) {}, (profile) => emit(!profile.activated));
  }

  /// Forces a fresh check against the backend (e.g. called on a manual
  /// pull-to-refresh) — useful since activation is flipped by an admin on
  /// the dashboard and this cubit otherwise only re-syncs on auth changes.
  void refresh() {
    _loadedKey = null;
    _sync(_authBloc.state);
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    return super.close();
  }
}
