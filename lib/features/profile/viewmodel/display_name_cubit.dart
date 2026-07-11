import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/viewmodel/auth_bloc.dart';
import '../model/profile_repository.dart';

/// Tracks the active profile's display name (seller nickname / customer
/// username) so any screen — not just Home — can show it without each
/// re-fetching the profile itself.
class DisplayNameCubit extends Cubit<String?> {
  final ProfileRepository _repository;
  late final StreamSubscription<AuthState> _authSub;
  String? _loadedKey;

  DisplayNameCubit({
    required ProfileRepository repository,
    required AuthBloc authBloc,
  }) : _repository = repository,
       super(null) {
    _sync(authBloc.state);
    _authSub = authBloc.stream.listen(_sync);
  }

  void _sync(AuthState state) {
    final user = authStateUser(state);
    if (user == null) {
      _loadedKey = null;
      emit(null);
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
    result.fold((_) => emit(null), (profile) => emit(profile.displayName));
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    return super.close();
  }
}
