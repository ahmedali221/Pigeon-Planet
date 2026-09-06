import 'dart:async';
import 'dart:io' show Platform;

import 'package:awesome_notifications/awesome_notifications.dart'
    hide NotificationModel;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../router/app_router.dart';
import '../../features/auth/viewmodel/auth_bloc.dart';
import '../../features/notifications/model/notifications_repository.dart';
import '../../features/notifications/view/pages/notifications_page.dart';
import 'local_notification_service.dart';

/// Runs in a separate background isolate whenever a push arrives while the
/// app is backgrounded or fully killed — must be a top-level function (Dart
/// requirement for [FirebaseMessaging.onBackgroundMessage]) and re-inits
/// Firebase since that isolate starts from scratch.
///
/// There is nothing to draw here: for a backgrounded/killed app, the OS
/// itself renders the notification straight from the message's
/// `notification` payload, using the channel/icon/color declared in
/// AndroidManifest.xml (Android) or the alert configured in Firebase/APNs
/// (iOS) — see docs/FCM_SETUP.md.
@pragma('vm:entry-point')
Future<void> pushNotificationBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/// Wraps Firebase Cloud Messaging: requests notification permission,
/// keeps the backend's copy of this device's FCM token in sync with login
/// state, shows a local notification for pushes that arrive in the
/// foreground (FCM doesn't auto-display those), and routes a notification
/// tap to [NotificationsPage] whether the app was backgrounded or cold-
/// started from a killed state.
///
/// [LocalNotificationService] still owns the actual notification channel —
/// this service only decides *when* to draw a foreground one, so push and
/// in-app notifications stay visually consistent. See docs/FCM_SETUP.md for
/// the Firebase project setup and the backend contract this depends on.
class PushNotificationService {
  final NotificationsRepository _repository;
  final AuthBloc _authBloc;

  StreamSubscription<AuthState>? _authSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;
  StreamSubscription<String>? _tokenRefreshSub;
  String? _registeredToken;
  bool _hasSession = false;

  PushNotificationService({
    required NotificationsRepository repository,
    required AuthBloc authBloc,
  }) : _repository = repository,
       _authBloc = authBloc;

  Future<void> initialize() async {
    // Web push needs a separate VAPID-key setup the mobile app doesn't use.
    if (kIsWeb) return;

    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    // iOS won't display a foreground notification unless explicitly opted
    // in; Android ignores this call.
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    _foregroundSub = FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    _openedAppSub = FirebaseMessaging.onMessageOpenedApp.listen(
      (_) => _openNotifications(),
    );
    _tokenRefreshSub = messaging.onTokenRefresh.listen(_onToken);

    // The app was cold-started by tapping a push (not just backgrounded).
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) _openNotifications();

    _hasSession = authStateUser(_authBloc.state) != null;
    if (_hasSession) unawaited(_fetchAndRegisterToken());
    _authSub = _authBloc.stream.listen(_onAuthChanged);
  }

  void _onAuthChanged(AuthState state) {
    final signedIn = authStateUser(state) != null;
    if (signedIn == _hasSession) return;
    _hasSession = signedIn;
    if (signedIn) {
      unawaited(_fetchAndRegisterToken());
    } else {
      unawaited(_unregisterToken());
    }
  }

  Future<void> _fetchAndRegisterToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) await _onToken(token);
  }

  Future<void> _onToken(String token) async {
    if (!_hasSession || token == _registeredToken) return;
    final platform = Platform.isIOS ? 'ios' : 'android';
    final result = await _repository.registerDeviceToken(
      token,
      platform: platform,
    );
    result.fold((_) {}, (_) => _registeredToken = token);
  }

  Future<void> _unregisterToken() async {
    final token = _registeredToken;
    _registeredToken = null;
    if (token != null) await _repository.unregisterDeviceToken(token);
  }

  /// Foreground pushes never auto-display (Android never shows them at all;
  /// iOS only with the opt-in above, which platform bugs make unreliable
  /// with data payloads) — draw one through the same channel as
  /// [LocalNotificationService] so it looks identical to a locally-observed
  /// notification.
  void _onForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: message.hashCode & 0x7fffffff,
        channelKey: LocalNotificationService.channelKey,
        title: notification.title ?? '',
        body: notification.body ?? '',
        notificationLayout: NotificationLayout.Default,
        payload: message.data.map((key, value) => MapEntry(key, '$value')),
      ),
    );
  }

  void _openNotifications() {
    final context = AppRouter.rootNavigatorKey.currentState?.context;
    if (context == null) return;
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const NotificationsPage()));
  }

  Future<void> dispose() async {
    await _authSub?.cancel();
    await _foregroundSub?.cancel();
    await _openedAppSub?.cancel();
    await _tokenRefreshSub?.cancel();
  }
}
