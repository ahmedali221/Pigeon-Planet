import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;

import 'package:web_socket_channel/web_socket_channel.dart';

import '../constants/api_constants.dart';
import 'token_storage.dart';

const int _authFailedCloseCode = 4401;

/// Live bid/comment feed for one auction item, shared by the page's bidders
/// section and its discussion section — both listen to the same connection
/// instead of opening one socket each.
///
/// Unlike [NotificationSocketService] (an app-wide singleton, connected for
/// as long as the user is logged in, with exponential backoff and
/// lifecycle/connectivity-aware reconnects), this is created fresh per
/// screen visit and torn down on [dispose] — a fixed short retry delay is
/// enough for a page-scoped connection; if it can't recover, leaving and
/// reopening the page reconnects it.
class AuctionItemSocketService {
  final int itemId;
  final TokenStorage _tokenStorage;

  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _channelSub;
  Timer? _reconnectTimer;
  bool _connecting = false;
  bool _disposed = false;

  AuctionItemSocketService({
    required this.itemId,
    required TokenStorage tokenStorage,
  }) : _tokenStorage = tokenStorage;

  Future<void> connect() async {
    if (_disposed || _connecting || _channel != null) return;
    _connecting = true;
    _reconnectTimer?.cancel();

    try {
      final token = await _tokenStorage.getAccessToken();
      if (token == null) return;

      final channel = WebSocketChannel.connect(
        Uri.parse(ApiConstants.auctionItemWebSocketUrl(itemId)),
      );
      await channel.ready;
      _channel = channel;

      channel.sink.add(jsonEncode({'type': 'auth', 'token': token}));

      _channelSub = channel.stream.listen(
        _onData,
        onDone: () => _onClosed(channel.closeCode),
        onError: (_) => _onClosed(null),
        cancelOnError: true,
      );
    } catch (_) {
      _channel = null;
      _scheduleReconnect();
    } finally {
      _connecting = false;
    }
  }

  void _onData(dynamic raw) {
    try {
      final decoded = jsonDecode(raw as String) as Map<String, dynamic>;
      _messageController.add(decoded);
    } catch (e) {
      dev.log('Failed to decode auction item socket message: $e', name: 'WS_AUCTION');
    }
  }

  void _onClosed(int? closeCode) {
    final wasConnected = _channel != null;
    _channel = null;
    _channelSub = null;
    if (_disposed || !wasConnected) return;
    if (closeCode == _authFailedCloseCode) return;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), connect);
  }

  Future<void> dispose() async {
    _disposed = true;
    _reconnectTimer?.cancel();
    await _channelSub?.cancel();
    await _channel?.sink.close();
    _channel = null;
    await _messageController.close();
  }
}
