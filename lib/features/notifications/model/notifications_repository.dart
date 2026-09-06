import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import 'datasources/notifications_remote_datasource.dart';

abstract class NotificationsRepository {
  Future<Either<Failure, NotificationsPageResult>> getNotifications({int page = 1});
  Future<Either<Failure, int>> getUnreadCount();
  Future<Either<Failure, void>> markRead(int id);
  Future<Either<Failure, int>> markAllRead();
  Future<Either<Failure, void>> registerDeviceToken(
    String token, {
    required String platform,
  });
  Future<Either<Failure, void>> unregisterDeviceToken(String token);
}
