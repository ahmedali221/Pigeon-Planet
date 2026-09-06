import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/notifications/model/notification_model.dart';

void main() {
  test('submitted payment notification maps to its mobile type', () {
    final notification = NotificationModel(
      id: 1,
      notificationType: 'payment_request_submitted',
      title: 'Payment proof received',
      body: 'The seller will review it.',
      isRead: false,
      created: DateTime.utc(2026, 1, 1),
    );

    expect(notification.type, NotificationType.paymentRequestSubmitted);
  });
}
