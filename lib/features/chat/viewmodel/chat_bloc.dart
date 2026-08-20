import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../core/network/notification_socket_service.dart';
import '../model/chat_conversation_model.dart';
import '../model/chat_message_model.dart';
import '../model/chat_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';

export 'chat_event.dart';
export 'chat_state.dart';

// Internal socket events — defined here so they stay private to this file.
class _ChatMessagePushed extends ChatEvent {
  final Map<String, dynamic> payload;
  const _ChatMessagePushed(this.payload);
}

class _ChatSocketReconnected extends ChatEvent {
  const _ChatSocketReconnected();
}

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _repository;
  final NotificationSocketService _socketService;
  StreamSubscription<Map<String, dynamic>>? _socketSub;
  StreamSubscription<void>? _socketConnectedSub;

  /// Whether a chat room is currently on screen — tracked separately from
  /// [ChatState.activeConversationId] because that id is deliberately not
  /// cleared on close (so the room can rebuild during its close animation),
  /// but a socket push for that same conversation after the user has left
  /// must NOT be treated as "currently being viewed".
  bool _roomOpen = false;

  ChatBloc({
    required ChatRepository repository,
    required NotificationSocketService socketService,
  })  : _repository = repository,
        _socketService = socketService,
        super(const ChatState()) {
    on<ChatStarted>(_onStarted);
    on<ChatConversationStartRequested>(_onStartConversation);
    on<ChatRoomOpened>(_onRoomOpened);
    on<ChatRoomClosed>(_onRoomClosed);
    on<ChatMessageSent>(_onMessageSent);
    on<ChatMarkReadRequested>(_onMarkRead);
    on<_ChatMessagePushed>(_onMessagePushed);
    on<_ChatSocketReconnected>(_onSocketReconnected);
    _socketSub = _socketService.messages.listen(_onSocketMessage);
    _socketConnectedSub =
        _socketService.onConnected.listen((_) => add(const _ChatSocketReconnected()));
  }

  @override
  Future<void> close() {
    _socketSub?.cancel();
    _socketConnectedSub?.cancel();
    return super.close();
  }

  void _onSocketMessage(Map<String, dynamic> message) {
    if (isClosed || message['type'] != 'chat.message') return;
    add(_ChatMessagePushed(message));
  }

  /// One-off catch-up after the socket reconnects — covers whatever was
  /// missed while disconnected. Not polling: this only fires on the
  /// (rare) reconnect event, never on a timer.
  Future<void> _onSocketReconnected(
      _ChatSocketReconnected e, Emitter<ChatState> emit) async {
    if (state.conversationsStatus != ChatStatus.initial) {
      final result = await _repository.listConversations();
      result.fold((_) {}, (convs) => emit(state.copyWith(conversations: convs)));
    }

    final activeId = state.activeConversationId;
    if (_roomOpen && activeId != null) {
      final msgResult = await _repository.listMessages(activeId);
      msgResult.fold((_) {}, (msgs) => emit(state.copyWith(messages: msgs)));
    }
  }

  Future<void> _onStarted(ChatStarted e, Emitter<ChatState> emit) async {
    emit(state.copyWith(
      conversationsStatus: ChatStatus.loading,
      myProfileType: e.profileType,
    ));
    final result = await _repository.listConversations();
    result.fold(
      (f) => emit(state.copyWith(
        conversationsStatus: ChatStatus.error,
        errorMessage: f.message,
      )),
      (convs) => emit(state.copyWith(
        conversationsStatus: ChatStatus.loaded,
        conversations: convs,
      )),
    );
  }

  Future<void> _onStartConversation(
      ChatConversationStartRequested e, Emitter<ChatState> emit) async {
    emit(state.copyWith(roomStatus: ChatRoomStatus.loading));
    final result = await _repository.getOrCreateConversation(e.receiverProfileId);
    result.fold(
      (f) {
        final isFollowGate = f is ValidationFailure &&
            f.message.toLowerCase().contains('follow');
        emit(state.copyWith(
          roomStatus: ChatRoomStatus.error,
          errorMessage: f.message,
          requiresFollow: isFollowGate,
        ));
      },
      (conv) {
        final exists = state.conversations.any((c) => c.id == conv.id);
        final updated =
            exists ? state.conversations : [conv, ...state.conversations];
        emit(state.copyWith(
          conversations: updated,
          activeConversationId: conv.id,
        ));
        add(ChatRoomOpened(conv.id));
      },
    );
  }

  Future<void> _onRoomOpened(
      ChatRoomOpened e, Emitter<ChatState> emit) async {
    _roomOpen = true;
    emit(state.copyWith(
      activeConversationId: e.conversationId,
      roomStatus: ChatRoomStatus.loading,
      clearMessages: true,
    ));
    final result = await _repository.listMessages(e.conversationId);
    result.fold(
      (f) => emit(state.copyWith(
        roomStatus: ChatRoomStatus.error,
        errorMessage: f.message,
      )),
      (msgs) {
        emit(state.copyWith(
          roomStatus: ChatRoomStatus.loaded,
          messages: msgs,
        ));
        if (!isClosed) add(ChatMarkReadRequested(e.conversationId));
      },
    );
  }

  Future<void> _onRoomClosed(
      ChatRoomClosed e, Emitter<ChatState> emit) async {
    _roomOpen = false;
  }

  Future<void> _onMessageSent(
      ChatMessageSent e, Emitter<ChatState> emit) async {
    final convId = state.activeConversationId;
    if (convId == null || e.body.trim().isEmpty) return;
    emit(state.copyWith(
      sendStatus: ChatSendStatus.sending,
      clearSendError: true,
    ));
    final result = await _repository.sendMessage(convId, e.body.trim());
    result.fold(
      (f) => emit(state.copyWith(
        sendStatus: ChatSendStatus.error,
        sendError: f.message,
      )),
      (msg) => emit(state.copyWith(
        sendStatus: ChatSendStatus.idle,
        messages: [...state.messages, msg],
        conversations: _withConversationPreview(
          convId,
          lastMessage: msg.body,
          lastMessageAt: msg.createdAt,
        ),
      )),
    );
  }

  Future<void> _onMarkRead(
      ChatMarkReadRequested e, Emitter<ChatState> emit) async {
    await _repository.markRead(e.conversationId);
    final updated = state.conversations
        .map((c) => c.id == e.conversationId ? c.copyWith(unreadCount: 0) : c)
        .toList();
    emit(state.copyWith(conversations: updated));
  }

  Future<void> _onMessagePushed(
      _ChatMessagePushed e, Emitter<ChatState> emit) async {
    final messageJson = e.payload['message'];
    if (messageJson is! Map<String, dynamic>) return;
    final message = ChatMessageModel.fromJson(messageJson);
    final conversationId = message.conversationId;
    if (conversationId == null) return;

    final isOpenRoom =
        _roomOpen && state.activeConversationId == conversationId;
    if (isOpenRoom) {
      emit(state.copyWith(messages: [...state.messages, message]));
    }

    final hasConversation =
        state.conversations.any((c) => c.id == conversationId);
    if (!hasConversation) {
      // First message from a brand-new conversation started by the other
      // side — a one-off refetch rather than periodic polling.
      final result = await _repository.listConversations();
      result.fold((_) {}, (convs) => emit(state.copyWith(conversations: convs)));
    } else {
      final unreadCount = isOpenRoom
          ? 0
          : (e.payload['conversation_unread_count'] as num?)?.toInt() ?? 0;
      emit(state.copyWith(
        conversations: _withConversationPreview(
          conversationId,
          lastMessage: message.body,
          lastMessageAt: message.createdAt,
          unreadCount: unreadCount,
        ),
      ));
    }

    if (isOpenRoom && !isClosed) add(ChatMarkReadRequested(conversationId));
  }

  List<ChatConversationModel> _withConversationPreview(
    int conversationId, {
    required String lastMessage,
    required DateTime lastMessageAt,
    int? unreadCount,
  }) {
    final updated = state.conversations.map((c) {
      if (c.id != conversationId) return c;
      return c.copyWith(
        lastMessage: lastMessage,
        lastMessageAt: lastMessageAt,
        unreadCount: unreadCount,
      );
    }).toList();
    updated.sort((a, b) {
      final aAt = a.lastMessageAt;
      final bAt = b.lastMessageAt;
      if (aAt == null && bAt == null) return 0;
      if (aAt == null) return 1;
      if (bAt == null) return -1;
      return bAt.compareTo(aAt);
    });
    return updated;
  }
}
