
import 'dart:async';

import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/order_repository.dart';
import 'auth_controller.dart';

class NotificationController extends GetxController {
  final NotificationRepository _repository =
      Get.find<NotificationRepository>();

  final OrderRepository _orderRepository = Get.find<OrderRepository>();

  final AuthController _authController = Get.find<AuthController>();

  final RxList<NotificationModel> notifications =
      <NotificationModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxString errorMessage = ''.obs;

  int get unreadCount =>
      notifications.where((item) => !item.isRead).length;

  String? get _uid => _authController.currentUser.value?.uid;

  String? get _role =>
      _authController.currentUser.value?.activeRole;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    final uid = _uid;
    final role = _role;

    if (uid == null ||
        role == null ||
        (role != 'buyer' && role != 'seller')) {
      notifications.clear();
      errorMessage.value = 'Sesi pengguna tidak ditemukan.';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _repository.getNotifications(
        uid: uid,
        role: role,
      );

      notifications.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Gagal memuat notifikasi.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openNotification(
    NotificationModel notification,
  ) async {
    if (isUpdating.value) return;

    final uid = _uid;
    final role = _role;

    if (uid == null || role == null) {
      Get.snackbar('Gagal', 'Sesi pengguna tidak ditemukan.');
      return;
    }

    final type = notification.type.toLowerCase();

    final isBuyerOrderNotification =
        role == 'buyer' &&
        notification.targetRole == 'buyer' &&
        ['order_status', 'cancellation_update'].contains(type);

    final isSellerOrderNotification =
        role == 'seller' &&
        notification.targetRole == 'seller' &&
        ['new_order', 'order_received'].contains(type);

    final isOrderNotification =
        [
          'order_status',
          'cancellation_update',
          'new_order',
          'order_received',
        ].contains(type);

    if (!isBuyerOrderNotification && !isSellerOrderNotification) {
      if (isOrderNotification) {
        Get.snackbar(
          'Tidak dapat membuka pesanan',
          'Notifikasi ini tidak sesuai dengan peran akun aktif.',
        );
        return;
      }

      await markAsRead(notification);
      return;
    }

    final orderId = notification.referenceId?.trim();

    if (orderId == null || orderId.isEmpty) {
      Get.snackbar(
        'Pesanan tidak ditemukan',
        'Notifikasi ini tidak memiliki referensi pesanan.',
      );
      return;
    }

    try {
      isUpdating.value = true;

      final order = await _orderRepository.getOrderById(orderId);

      if (order == null) {
        Get.snackbar(
          'Pesanan tidak ditemukan',
          'Pesanan mungkin sudah tidak tersedia.',
        );
        return;
      }

      if (isBuyerOrderNotification && order.buyerId != uid) {
        Get.snackbar(
          'Akses ditolak',
          'Pesanan ini bukan milik akun buyer yang sedang aktif.',
        );
        return;
      }

      if (isSellerOrderNotification && order.sellerId != uid) {
        Get.snackbar(
          'Akses ditolak',
          'Pesanan ini bukan milik akun seller yang sedang aktif.',
        );
        return;
      }

      if (isBuyerOrderNotification) {
        unawaited(
          Get.toNamed(
            AppRoutes.orderDetail,
            arguments: order,
          ),
        );
      } else {
        unawaited(
          Get.toNamed(
            AppRoutes.sellerOrders,
            arguments: {'openOrderId': order.id},
          ),
        );
      }

      await _markAsReadInternal(notification);
    } catch (e) {
      Get.snackbar(
        'Gagal membuka pesanan',
        'Terjadi kendala saat membuka detail pesanan.',
      );
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> markAsRead(NotificationModel notification) async {
    if (notification.isRead || isUpdating.value) return;

    try {
      isUpdating.value = true;
      await _markAsReadInternal(notification);
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Notifikasi belum berhasil ditandai sudah dibaca.',
      );
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> _markAsReadInternal(
    NotificationModel notification,
  ) async {
    if (notification.isRead) return;

    final uid = _uid;
    if (uid == null) return;

    await _repository.markAsRead(
      uid: uid,
      notificationId: notification.id,
    );

    final index = notifications.indexWhere(
      (item) => item.id == notification.id,
    );

    if (index != -1) {
      notifications[index] = notification.copyWith(isRead: true);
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
