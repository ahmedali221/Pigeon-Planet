import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/viewmodel/auth_bloc.dart';
import '../../features/profile/model/profile_repository.dart';
import 'currency_catalog.dart';
import 'currency_state.dart';
import 'exchange_rates_repository.dart';

export 'currency_state.dart';

/// App-wide source of truth for "what currency should prices be shown in".
/// Mirrors the pattern used by `DisplayNameCubit`: a lazy singleton that
/// listens to [AuthBloc] and refetches the active profile's currency
/// whenever the session or active profile changes, plus loads EGP-based
/// exchange rates once so every price display can convert instantly.
class CurrencyCubit extends Cubit<CurrencyState> {
  final ProfileRepository _profileRepository;
  final ExchangeRatesRepository _ratesRepository;
  late final StreamSubscription<AuthState> _authSub;
  String? _loadedKey;

  CurrencyCubit({
    required ProfileRepository profileRepository,
    required ExchangeRatesRepository ratesRepository,
    required AuthBloc authBloc,
  }) : _profileRepository = profileRepository,
       _ratesRepository = ratesRepository,
       super(const CurrencyState()) {
    _loadRates();
    _sync(authBloc.state);
    _authSub = authBloc.stream.listen(_sync);
  }

  Future<void> _loadRates() async {
    final rates = await _ratesRepository.getRates();
    if (isClosed) return;
    emit(state.copyWith(rates: rates, ratesLoaded: true));
  }

  void _sync(AuthState authState) {
    final user = authStateUser(authState);
    if (user == null) {
      _loadedKey = null;
      emit(state.copyWith(currencyCode: ''));
      return;
    }
    final profileType = user.isSeller ? 'Seller' : 'Customer';
    final key = '$profileType:${user.accessToken}';
    if (_loadedKey == key) return;
    _loadedKey = key;
    _fetchProfileCurrency(profileType, key);
  }

  Future<void> _fetchProfileCurrency(String profileType, String key) async {
    final result = await _profileRepository.getProfile(profileType);
    if (isClosed || _loadedKey != key) return;
    result.fold((_) {}, (profile) => setCurrency(profile.currency));
  }

  /// Forces the displayed currency to [code] immediately — used right after
  /// the user changes their currency in Edit Profile, so the whole app
  /// reflects the new choice without waiting for the next profile refetch.
  void setCurrency(String code) {
    if (!CurrencyCatalog.all.containsKey(code)) {
      throw ArgumentError.value(code, 'code', 'Unsupported profile currency');
    }
    final normalized = code;
    if (normalized == state.currencyCode) return;
    emit(state.copyWith(currencyCode: normalized));
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    return super.close();
  }
}
