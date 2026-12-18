import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/locale/locale_service.dart';
import '../../auth/viewmodel/auth_bloc.dart';
import '../model/repositories/app_ads_repository.dart';

/// Manager-controlled ticker messages, shared by every screen's tape. An
/// empty list means "use the built-in messages". Reloaded when the signed-in
/// profile (audience) or the app language changes.
class TickerMessagesCubit extends Cubit<List<String>> {
  final AppAdsRepository _repository;
  final AuthBloc _authBloc;
  late final StreamSubscription<AuthState> _authSub;
  String? _loadedKey;

  TickerMessagesCubit({
    required AppAdsRepository repository,
    required AuthBloc authBloc,
  }) : _repository = repository,
       _authBloc = authBloc,
       super(const []) {
    _authSub = authBloc.stream.listen((_) => ensureLoaded());
  }

  /// Safe to call often: only hits the network when the audience or language
  /// differs from what is already loaded.
  Future<void> ensureLoaded() async {
    final user = authStateUser(_authBloc.state);
    if (user == null) {
      _loadedKey = null;
      if (state.isNotEmpty) emit(const []);
      return;
    }
    final key =
        '${user.isSeller ? 'Seller' : 'Customer'}:${user.accessToken}:'
        '${LocaleService.isArabic ? 'ar' : 'en'}';
    if (_loadedKey == key) return;
    _loadedKey = key;
    final messages = await _repository.tickerMessages();
    if (isClosed || _loadedKey != key) return;
    emit(messages);
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    return super.close();
  }
}
