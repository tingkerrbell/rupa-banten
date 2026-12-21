import '../../models/notification_model.dart';
import '../../providers/remote/firestore_provider.dart';
import '../notification_repository.dart';

class FirestoreNotificationRepository implements NotificationRepository {
  final FirestoreProvider _provider;

  FirestoreNotificationRepository({FirestoreProvider? provider})
    : _provider = provider ?? FirestoreProvider();

  String _path(String uid) => 'users/$uid/notifications';

  @override
  Future<List<NotificationModel>> getNotifications({
    required String uid,
    required String role,
  }) async {
    final snapshot = await _provider
        .collection(_path(uid))
        .where('targetRole', isEqualTo: role)
        .get();

    final notifications = snapshot.docs.map((doc) {
      return NotificationModel.fromJson({...doc.data(), 'id': doc.id});
    }).toList();

    notifications.sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );

    return notifications;
  }

  @override
  Future<void> createNotification({
    required String uid,
    required NotificationModel notification,
  }) async {
    await _provider
        .document('${_path(uid)}/${notification.id}')
        .set(notification.toJson());
  }

  @override
  Future<void> markAsRead({
    required String uid,
    required String notificationId,
  }) async {
    await _provider.document('${_path(uid)}/$notificationId').update({
      'isRead': true,
    });
  }

  @override
  Future<void> markAllAsRead({
    required String uid,
    required String role,
  }) async {
    final snapshot = await _provider
        .collection(_path(uid))
        .where('targetRole', isEqualTo: role)
        .where('isRead', isEqualTo: false)
        .get();

    if (snapshot.docs.isEmpty) return;

    final batch = _provider.collection(_path(uid)).firestore.batch();

    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    await batch.commit();
  }
}
