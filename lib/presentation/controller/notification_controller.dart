import 'package:get/get.dart';

import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';
import 'auth_controller.dart';

class NotificationController extends GetxController {
  final NotificationRepository _repository = Get.find<NotificationRepository>();

  final AuthController _authController = Get.find<AuthController>();

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxString errorMessage = ''.obs;

  int get unreadCount => notifications.where((item) => !item.isRead).length;

  String? get _uid => _authController.currentUser.value?.uid;

  String? get _role => _authController.currentUser.value?.activeRole;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    final uid = _uid;
    final role = _role;

    if (uid == null || role == null || (role != 'buyer' && role != 'seller')) {
      notifications.clear();
      errorMessage.value = 'Sesi pengguna tidak ditemukan.';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _repository.getNotifications(uid: uid, role: role);

      notifications.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Gagal memuat notifikasi.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(NotificationModel notification) async {
    if (notification.isRead) return;

    final uid = _uid;
    if (uid == null) return;

    try {
      isUpdating.value = true;

      await _repository.markAsRead(uid: uid, notificationId: notification.id);

      final index = notifications.indexWhere(
        (item) => item.id == notification.id,
      );

      if (index != -1) {
        notifications[index] = notification.copyWith(isRead: true);
      }
    } catch (e) {
      Get.snackbar('Gagal', 'Notifikasi belum berhasil ditandai sudah dibaca.');
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> markAllAsRead() async {
    final uid = _uid;
    final role = _role;

    if (uid == null || role == null || unreadCount == 0) return;

    try {
      isUpdating.value = true;

      await _repository.markAllAsRead(uid: uid, role: role);

      for (var i = 0; i < notifications.length; i++) {
        notifications[i] = notifications[i].copyWith(isRead: true);
      }
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Semua notifikasi belum berhasil ditandai sudah dibaca.',
      );
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> refreshNotifications() => loadNotifications();
}
