import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/app_lifecycle_service.dart';
import '../../../core/services/local_notification_service.dart';
import '../../auth/viewmodel/auth_bloc.dart';
import '../model/notifications_repository.dart';
import 'app_notifications_state.dart';

export 'app_notifications_state.dart';

/// App-wide single source of truth for notifications polling. Replaces the
/// separate 30s timers that used to live in `HomeBloc` and
/// `NotificationsBloc` so both read the same unread count without drifting.
///
/// Also owns the "new item since last poll" diff: on every tick, items with
/// an id above the last-seen watermark are considered new. The very first
/// poll after (re)starting only seeds the watermark — it never fires a
/// notification for a user's pre-existing unread backlog. When new items are
/// found and the app is backgrounded, each one is surfaced as an OS
/// notification via [LocalNotificationService].
class AppNotificationsCubit extends Cubit<AppNotificationsState> {
  final NotificationsRepository _repository;
  final AppLifecycleService _lifecycleService;
  Timer? _pollTimer;
  StreamSubscription<AuthState>? _authSub;
  int? _lastMaxId;

  AppNotificationsCubit({
    required NotificationsRepository repository,
    required AppLifecycleService lifecycleService,
    required AuthBloc authBloc,
  })  : _repository = repository,
        _lifecycleService = lifecycleService,
        super(const AppNotificationsState()) {
    _sync(authBloc.state);
    _authSub = authBloc.stream.listen(_sync);
  }

  void _sync(AuthState authState) {
    if (authStateUser(authState) != null) {
      _startPolling();
    } else {
      _stopPolling();
    }
  }

  void _startPolling() {
    if (_pollTimer != null) return;
    _lastMaxId = null;
    emit(const AppNotificationsState());
    _poll();
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) => _poll());
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _lastMaxId = null;
    emit(const AppNotificationsState());
  }

  Future<void> _poll() async {
    final listResult = await _repository.getNotifications(page: 1);
    final countResult = await _repository.getUnreadCount();
    if (isClosed) return;

    final unreadCount = countResult.fold((_) => state.unreadCount, (c) => c);

    listResult.fold((_) {}, (page) {
      final items = page.notifications;
      final maxId = items.isEmpty
          ? null
          : items.map((n) => n.id).reduce((a, b) => a > b ? a : b);

      if (_lastMaxId == null) {
        _lastMaxId = maxId ?? 0;
      } else {
        final newItems = items.where((n) => n.id > _lastMaxId!).toList();
        if (maxId != null && maxId > _lastMaxId!) _lastMaxId = maxId;
        if (newItems.isNotEmpty && !_lifecycleService.isForeground) {
          for (final item in newItems) {
            LocalNotificationService.showNotification(item);
          }
        }
      }

      emit(state.copyWith(unreadCount: unreadCount, notifications: items));
    });
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    _authSub?.cancel();
    return super.close();
  }
}
