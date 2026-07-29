import 'package:awesome_notifications/awesome_notifications.dart'
    hide NotificationModel;
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../router/app_router.dart';
import '../../features/notifications/model/notification_model.dart';
import '../../features/notifications/view/pages/notifications_page.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Wraps `awesome_notifications` for OS-level (device tray) notifications —
/// fired by [AppNotificationsCubit] when the poller detects a new
/// notification while the app is backgrounded.
class LocalNotificationService {
  static const channelKey = 'pigeon_planet_notifications';

  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(null, [
      NotificationChannel(
        channelKey: channelKey,
        channelName: localizedText(
          ar: 'إشعارات بيجن بلانت',
          en: 'Pigeon Planet Notifications',
        ),
        channelDescription: localizedText(
          ar: 'إشعارات المزادات والرسائل والتحديثات',
          en: 'Auction, message, and update notifications',
        ),
        defaultColor: AppColors.primary,
        importance: NotificationImportance.High,
      ),
    ], debug: false);
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceived,
    );
  }

  static Future<void> requestPermission() async {
    final allowed = await AwesomeNotifications().isNotificationAllowed();
    if (!allowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  }

  static Future<void> showNotification(NotificationModel item) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: item.id,
        channelKey: channelKey,
        title: item.title,
        body: item.body.isNotEmpty ? item.body : item.title,
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }

  @pragma('vm:entry-point')
  static Future<void> _onActionReceived(ReceivedAction receivedAction) async {
    final context = AppRouter.rootNavigatorKey.currentState?.context;
    if (context == null) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => NotificationsPage()));
  }
}
