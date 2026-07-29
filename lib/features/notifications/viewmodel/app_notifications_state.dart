import 'package:equatable/equatable.dart';

import '../model/notification_model.dart';

class AppNotificationsState extends Equatable {
  final int unreadCount;
  final List<NotificationModel> notifications;

  const AppNotificationsState({
    this.unreadCount = 0,
    this.notifications = const [],
  });

  AppNotificationsState copyWith({
    int? unreadCount,
    List<NotificationModel>? notifications,
  }) =>
      AppNotificationsState(
        unreadCount: unreadCount ?? this.unreadCount,
        notifications: notifications ?? this.notifications,
      );

  @override
  List<Object?> get props => [unreadCount, notifications];
}
