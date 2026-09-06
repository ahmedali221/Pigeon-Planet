import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:web_socket_channel/web_socket_channel.dart';

import '../constants/api_constants.dart';
import '../locale/locale_service.dart';
import '../services/app_lifecycle_service.dart';
import 'dio_client.dart';
import 'token_storage.dart';

/// Close code the backend sends when the auth handshake message never
/// arrives in time, or the token it carried was invalid/expired.
const int _authFailedCloseCode = 4401;

/// Maintains a single persistent WebSocket connection to the notifications
/// channel and exposes every decoded server message as a broadcast stream.
///
/// The JWT is never put in the connection URL (nginx access logs would
/// capture it in plaintext) — instead, the very first message sent after
/// the socket opens is `{"type": "auth", "token": "<access_jwt>"}`, per the
/// backend's `NotificationConsumer` contract.
///
/// This service only manages the transport; [AppNotificationsCubit] owns
/// when to call [connect]/[disconnect] (mirroring how it already owns
/// start/stop of its reconciliation poll based on auth state).
class NotificationSocketService {
  final TokenStorage _tokenStorage;
  final DioClient _dioClient;
  final AppLifecycleService _lifecycleService;

  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  final _connectedController = StreamController<void>.broadcast();

  /// Fires each time the socket (re)connects — used to trigger an immediate
  /// out-of-band reconciliation fetch instead of waiting for the next
  /// scheduled poll, so anything missed while disconnected is caught up
  /// right away.
  Stream<void> get onConnected => _connectedController.stream;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _channelSub;
  StreamSubscription<AppLifecycleState>? _lifecycleSub;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _reconnectTimer;
  bool _connecting = false;
  bool _disposed = false;
  int _retryAttempt = 0;

  NotificationSocketService({
    required TokenStorage tokenStorage,
    required DioClient dioClient,
    required AppLifecycleService lifecycleService,
  }) : _tokenStorage = tokenStorage,
       _dioClient = dioClient,
       _lifecycleService = lifecycleService {
    _lifecycleSub = _lifecycleService.stream.listen(_onLifecycleChanged);
    _connectivitySub = Connectivity().onConnectivityChanged.listen(
      _onConnectivityChanged,
    );
    LocaleService.notifier.addListener(_onLocaleChanged);
  }

  bool get isConnected => _channel != null;

  Future<void> connect() async {
    if (_disposed || _connecting || _channel != null) return;
    _connecting = true;
    _reconnectTimer?.cancel();

    try {
      final token = await _tokenStorage.getAccessToken();
      if (token == null) return;

      final channel = WebSocketChannel.connect(
        Uri.parse(ApiConstants.notificationsWebSocketUrl),
      );
      await channel.ready;
      _channel = channel;

      channel.sink.add(
        jsonEncode({
          'type': 'auth',
          'token': token,
          'lang': LocaleService.isArabic ? 'ar' : 'en',
        }),
      );
      _retryAttempt = 0;
      _connectedController.add(null);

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

  /// Tears down and re-opens the socket so it re-authenticates with
  /// whatever access token is currently in [TokenStorage]. [connect] alone
  /// is a no-op while a channel is already open, so this is required after
  /// anything that mints a new token for a *different* profile (e.g.
  /// switching between a dual-profile user's Seller/Customer profiles) —
  /// otherwise the socket stays joined to the previous profile's
  /// notification group indefinitely.
  Future<void> reconnect() async {
    await disconnect();
    await connect();
  }

  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _retryAttempt = 0;
    await _channelSub?.cancel();
    _channelSub = null;
    await _channel?.sink.close();
    _channel = null;
  }

  Future<void> dispose() async {
    _disposed = true;
    LocaleService.notifier.removeListener(_onLocaleChanged);
    await disconnect();
    await _lifecycleSub?.cancel();
    await _connectivitySub?.cancel();
    await _messageController.close();
    await _connectedController.close();
  }

  void _onData(dynamic raw) {
    try {
      final decoded = jsonDecode(raw as String) as Map<String, dynamic>;
      _messageController.add(decoded);
    } catch (e) {
      dev.log(
        'Failed to decode notification socket message: $e',
        name: 'WS_NOTIF',
      );
    }
  }

  void _onClosed(int? closeCode) async {
    final wasConnected = _channel != null;
    _channel = null;
    _channelSub = null;
    if (_disposed || !wasConnected) return;

    if (closeCode == _authFailedCloseCode) {
      // Access token was rejected/expired — force a refresh via the same
      // flow Dio uses for REST 401s, then reconnect immediately with a
      // fresh token rather than backing off as if this were a network blip.
      final refreshed = await _dioClient.ensureFreshAccessToken(
        forceRefresh: true,
      );
      if (refreshed != null) {
        unawaited(connect());
        return;
      }
      // Refresh failed too (refresh token itself expired) — DioClient's
      // onUnauthorized stream already fires app-wide logout in this case;
      // AppNotificationsCubit will call disconnect() off the resulting
      // auth-state change, so don't schedule a reconnect here.
      return;
    }

    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    final seconds = min(30, pow(2, _retryAttempt).toInt());
    final jitterMs = Random().nextInt(500);
    _retryAttempt++;
    _reconnectTimer = Timer(
      Duration(seconds: seconds, milliseconds: jitterMs),
      connect,
    );
  }

  void _onLifecycleChanged(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _channel == null &&
        !_connecting) {
      _retryAttempt = 0;
      unawaited(connect());
    }
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final hasNetwork = results.any((r) => r != ConnectivityResult.none);
    if (hasNetwork && _channel == null && !_connecting) {
      // Network just came back (e.g. left airplane mode, switched off wifi
      // to cellular) — reconnect immediately instead of waiting out
      // whatever backoff delay was scheduled while offline.
      _retryAttempt = 0;
      unawaited(connect());
    }
  }

  void _onLocaleChanged() {
    if (_disposed || _channel == null) return;
    // Re-authenticate so subsequent live notifications use the same locale
    // that Dio now sends in Accept-Language for REST requests.
    unawaited(reconnect());
  }
}
