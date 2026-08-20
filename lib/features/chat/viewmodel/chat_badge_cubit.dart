import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/notification_socket_service.dart';
import '../model/chat_repository.dart';

/// App-wide unread chat message count. Seeded once via REST on
/// construction, then kept live by the same per-profile WebSocket
/// [NotificationSocketService] the notifications feature already owns —
/// every `chat.message` push carries the sender's updated total, so no
/// polling is needed. [refresh] remains for callers (e.g. after marking a
/// conversation read) that want an immediate on-demand recount.
class ChatBadgeCubit extends Cubit<int> {
  final ChatRepository _repository;
  final NotificationSocketService _socketService;
  StreamSubscription<Map<String, dynamic>>? _socketSub;
  StreamSubscription<void>? _socketConnectedSub;

  ChatBadgeCubit({
    required ChatRepository repository,
    required NotificationSocketService socketService,
  })  : _repository = repository,
        _socketService = socketService,
        super(0) {
    _socketSub = _socketService.messages.listen(_onSocketMessage);
    _socketConnectedSub = _socketService.onConnected.listen((_) => _fetchCount());
    _fetchCount();
  }

  Future<void> _fetchCount() async {
    final result = await _repository.listConversations();
    if (isClosed) return;
    result.fold(
      (_) {},
      (conversations) {
        final total =
            conversations.fold<int>(0, (sum, c) => sum + c.unreadCount);
        if (!isClosed) emit(total);
      },
    );
  }

  void _onSocketMessage(Map<String, dynamic> message) {
    if (message['type'] != 'chat.message') return;
    final total = (message['total_unread_count'] as num?)?.toInt();
    if (total != null) emit(total);
  }

  void refresh() => _fetchCount();

  @override
  Future<void> close() {
    _socketSub?.cancel();
    _socketConnectedSub?.cancel();
    return super.close();
  }
}
