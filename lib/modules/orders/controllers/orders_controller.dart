import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/models/notification_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../presentation/controller/auth_controller.dart';

class OrdersController extends GetxController {
  final _repo = Get.find<OrderRepository>();
  final _auth = Get.find<AuthController>();

  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final error = ''.obs;
  final busyOrderId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = '';

    try {
      final user = _auth.currentUser.value;
      if (user == null) {
        throw Exception('Sesi pengguna tidak ditemukan.');
      }

      final result = await _repo.getOrdersByBuyer(user.uid);

      result.sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      );

      orders.assignAll(result);
    } catch (e, st) {
      debugPrint('ORDERS ERROR: $e\n$st');
      error.value = 'Gagal memuat pesanan.';
    } finally {
      isLoading.value = false;
    }
  }

  OrderModel? findOrder(String orderId) {
    for (final order in orders) {
      if (order.id == orderId) return order;
    }
    return null;
  }

  Future<void> requestCancellation(OrderModel order, String reason) async {
    if (busyOrderId.value.isNotEmpty) return;

    final trimmedReason = reason.trim();

    if (trimmedReason.isEmpty) {
      Get.snackbar(
        'Alasan diperlukan',
        'Isi alasan pembatalan terlebih dahulu.',
      );
      return;
    }

    if (trimmedReason.length > 500) {
      Get.snackbar('Terlalu panjang', 'Alasan maksimal 500 karakter.');
      return;
    }

    final user = _auth.currentUser.value;
    if (user == null) {
      Get.snackbar('Gagal', 'Sesi login tidak ditemukan.');
      return;
    }

    busyOrderId.value = order.id;

    try {
      final latest = await _repo.getOrderById(order.id);

      if (latest == null) {
        Get.snackbar('Gagal', 'Pesanan tidak ditemukan.');
        return;
      }

      if (latest.buyerId != user.uid) {
        Get.snackbar('Gagal', 'Kamu tidak memiliki akses ke pesanan ini.');
        return;
      }

      if (!['pending', 'processing'].contains(latest.status)) {
        Get.snackbar(
          'Tidak dapat diajukan',
          'Pembatalan hanya bisa diajukan sebelum pesanan dikirim.',
        );
        await load();
        return;
      }

      if (latest.cancellationStatus != 'none') {
        Get.snackbar(
          'Pengajuan sudah ada',
          'Pesanan ini sudah memiliki pengajuan pembatalan.',
        );
        await load();
        return;
      }

      await _repo.requestCancellation(
        orderId: latest.id,
        reason: trimmedReason,
      );

      await load();

      Get.snackbar(
        'Pengajuan terkirim',
        'Permintaan pembatalan sedang menunggu persetujuan seller.',
      );
    } catch (e, st) {
      debugPrint('REQUEST CANCELLATION ERROR: $e\n$st');
      Get.snackbar(
        'Gagal mengajukan pembatalan',
        'Terjadi kendala. Silakan coba lagi.',
      );
    } finally {
      busyOrderId.value = '';
    }
  }

  Future<void> confirmReceived(OrderModel order) async {
    if (busyOrderId.value.isNotEmpty) return;

    final user = _auth.currentUser.value;

    if (user == null) {
      Get.snackbar('Gagal', 'Sesi login tidak ditemukan.');
      return;
    }

    busyOrderId.value = order.id;

    try {
      final latest = await _repo.getOrderById(order.id);

      if (latest == null) {
        Get.snackbar('Gagal', 'Pesanan tidak ditemukan.');
        return;
      }

      if (latest.buyerId != user.uid) {
        Get.snackbar('Gagal', 'Kamu tidak memiliki akses ke pesanan ini.');
        return;
      }

      if (latest.status != 'shipped') {
        Get.snackbar(
          'Tidak dapat dikonfirmasi',
          'Pesanan hanya bisa dikonfirmasi setelah dikirim.',
        );
        await load();
        return;
      }

      // Ubah status pesanan terlebih dahulu.
      await _repo.updateOrderStatus(orderId: latest.id, status: 'completed');

      // Kirim notifikasi kepada seller setelah update berhasil.
      await _notifySellerReceived(latest);

      await load();

      Get.snackbar(
        'Pesanan selesai',
        'Terima kasih! Pesanan berhasil dikonfirmasi telah diterima.',
      );
    } catch (e, st) {
      debugPrint('CONFIRM RECEIVED ERROR: $e\n$st');
      Get.snackbar(
        'Gagal mengonfirmasi',
        'Terjadi kendala saat mengonfirmasi pesanan. Silakan coba lagi.',
      );
    } finally {
      busyOrderId.value = '';
    }
  }

  Future<void> _notifySellerReceived(OrderModel order) async {
    try {
      final now = DateTime.now();

      await Get.find<NotificationRepository>()
          .createNotification(
            uid: order.sellerId,
            notification: NotificationModel(
              id: 'received_${order.id}_${now.microsecondsSinceEpoch}',
              title: 'Pesanan Telah Diterima',
              body: 'Buyer telah mengonfirmasi bahwa pesanan sudah diterima.',
              type: 'order_received',
              targetRole: 'seller',
              referenceId: order.id,
              isRead: false,
              createdAt: now,
            ),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e, st) {
      // Kegagalan notifikasi tidak membatalkan pesanan yang sudah selesai.
      debugPrint('ORDER RECEIVED NOTIFICATION ERROR: $e\n$st');
    }
  }
}
