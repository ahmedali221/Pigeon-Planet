import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/notification_socket_service.dart';
import '../../../core/services/local_notification_service.dart';
import '../../auth/viewmodel/auth_bloc.dart';
import '../model/notification_model.dart';
import '../model/notifications_repository.dart';
import 'app_notifications_state.dart';

export 'app_notifications_state.dart';

/// App-wide single source of truth for notifications. Owns both the
/// real-time [NotificationSocketService] (primary delivery path) and a
/// slow reconciliation poll (fallback for anything missed while the socket
/// was disconnected) — both funnel into the same watermark/dedup logic so
/// UI consumers (badges, the notifications list page) never need to know a
/// socket exists at all.
///
/// The very first sync after (re)starting only seeds the id watermark — it
/// never fires a notification for a user's pre-existing unread backlog.
/// Every genuinely new item, whether observed via the socket or the poll,
/// is surfaced as an OS notification via [LocalNotificationService]
/// unconditionally (regardless of foreground/background state).
class AppNotificationsCubit extends Cubit<AppNotificationsState> {
  static const _reconciliationPollInterval = Duration(minutes: 2);

  final NotificationsRepository _repository;
  final NotificationSocketService _socketService;
  Timer? _pollTimer;
  StreamSubscription<AuthState>? _authSub;
  StreamSubscription<Map<String, dynamic>>? _socketSub;
  StreamSubscription<void>? _socketConnectedSub;
  int? _lastMaxId;

  AppNotificationsCubit({
    required NotificationsRepository repository,
    required NotificationSocketService socketService,
    required AuthBloc authBloc,
  })  : _repository = repository,
        _socketService = socketService,
        super(const AppNotificationsState()) {
    _socketSub = _socketService.messages.listen(_onSocketMessage);
    _socketConnectedSub = _socketService.onConnected.listen((_) => _poll());
    _sync(authBloc.state);
    _authSub = authBloc.stream.listen(_sync);
  }

  void _sync(AuthState authState) {
    if (authStateUser(authState) != null) {
      _startPolling();
      unawaited(_socketService.connect());
    } else {
      _stopPolling();
      unawaited(_socketService.disconnect());
    }
  }

  void _startPolling() {
    if (_pollTimer != null) return;
    _lastMaxId = null;
    emit(const AppNotificationsState());
    _poll();
    _pollTimer =
        Timer.periodic(_reconciliationPollInterval, (_) => _poll());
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
      _markNewItems(items);
      emit(state.copyWith(unreadCount: unreadCount, notifications: items));
    });
  }

  /// Advances the id watermark and fires an OS notification for every item
  /// above it. Shared by both the poll and the socket path so a
  /// notification never pops twice regardless of which path observed it
  /// first.
  void _markNewItems(List<NotificationModel> items) {
    final maxId = items.isEmpty
        ? null
        : items.map((n) => n.id).reduce((a, b) => a > b ? a : b);

    if (_lastMaxId == null) {
      _lastMaxId = maxId ?? 0;
      return;
    }

    final newItems = items.where((n) => n.id > _lastMaxId!).toList();
    if (maxId != null && maxId > _lastMaxId!) _lastMaxId = maxId;
    for (final item in newItems) {
      LocalNotificationService.showNotification(item);
    }
  }

  void _onSocketMessage(Map<String, dynamic> message) {
    switch (message['type']) {
      case 'notification.new':
        final notificationJson = message['notification'];
        if (notificationJson is! Map<String, dynamic>) return;
        final item = NotificationModel.fromJson(notificationJson);
        _markNewItems([item, ...state.notifications]);
        final unreadCount =
            (message['unread_count'] as num?)?.toInt() ?? state.unreadCount;
        emit(state.copyWith(
          unreadCount: unreadCount,
          notifications: [item, ...state.notifications],
        ));
      case 'notification.read':
      case 'notification.all_read':
        final unreadCount = message['unread_count'];
        if (unreadCount is num) {
          emit(state.copyWith(unreadCount: unreadCount.toInt()));
        }
    }
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    _authSub?.cancel();
    _socketSub?.cancel();
    _socketConnectedSub?.cancel();
    return super.close();
  }
}
