import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/viewmodel/auth_bloc.dart';
import '../../features/profile/model/profile_repository.dart';
import 'timezone_catalog.dart';
import 'timezone_state.dart';

export 'timezone_state.dart';

/// App-wide source of truth for "what timezone should auction/event dates be
/// shown in". Mirrors [CurrencyCubit] exactly: a lazy singleton that listens
/// to [AuthBloc] and refetches the active profile's country whenever the
/// session or active profile changes, deriving an IANA zone from it via
/// [TimezoneCatalog] so every date display can convert instantly.
class TimezoneCubit extends Cubit<TimezoneState> {
  final ProfileRepository _profileRepository;
  late final StreamSubscription<AuthState> _authSub;
  String? _loadedKey;

  TimezoneCubit({
    required ProfileRepository profileRepository,
    required AuthBloc authBloc,
  }) : _profileRepository = profileRepository,
       super(const TimezoneState()) {
    _sync(authBloc.state);
    _authSub = authBloc.stream.listen(_sync);
  }

  void _sync(AuthState authState) {
    final user = authStateUser(authState);
    if (user == null) {
      _loadedKey = null;
      emit(const TimezoneState());
      return;
    }
    final profileType = user.isSeller ? 'Seller' : 'Customer';
    final key = '$profileType:${user.accessToken}';
    if (_loadedKey == key) return;
    _loadedKey = key;
    _fetchProfileCountry(profileType, key);
  }

  Future<void> _fetchProfileCountry(String profileType, String key) async {
    final result = await _profileRepository.getProfile(profileType);
    if (isClosed || _loadedKey != key) return;
    result.fold((_) {}, (profile) => setCountry(profile.country));
  }

  /// Forces the displayed timezone to the zone derived from [countryCode]
  /// immediately — used right after the user changes their country in Edit
  /// Profile, so the whole app reflects the new choice without waiting for
  /// the next profile refetch.
  void setCountry(String countryCode) {
    final location = TimezoneCatalog.forCountry(countryCode);
    if (location == state.locationName) return;
    emit(state.copyWith(locationName: location));
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    return super.close();
  }
}
