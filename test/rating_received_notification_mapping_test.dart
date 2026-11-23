import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/notifications/model/notification_model.dart';

void main() {
  test('rating received notification maps to its mobile type', () {
    final notification = NotificationModel(
      id: 1,
      notificationType: 'rating_received',
      title: 'Your product was rated',
      body: 'Buyer rated your product 5/5.',
      isRead: false,
      created: DateTime.utc(2026, 1, 1),
    );

    expect(notification.type, NotificationType.ratingReceived);
  });
}
