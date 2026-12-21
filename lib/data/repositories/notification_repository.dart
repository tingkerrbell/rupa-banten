import '../models/notification_model.dart';

abstract class NotificationRepository {
  Future<List<NotificationModel>> getNotifications({
    required String uid,
    required String role,
  });

  Future<void> createNotification({
    required String uid,
    required NotificationModel notification,
  });

  Future<void> markAsRead({
    required String uid,
    required String notificationId,
  });

  Future<void> markAllAsRead({required String uid, required String role});
}
