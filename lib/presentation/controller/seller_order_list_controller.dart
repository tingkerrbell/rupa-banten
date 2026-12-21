import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../data/models/notification_model.dart';
import '../../data/models/order_model.dart';
import '../../data/models/product_model.dart';
import '../../data/providers/local/connectivity_plus.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/product_repository.dart';
import '../views/seller/utils/product_form_validator.dart';
import '../views/seller/utils/seller_order_status.dart';
import 'auth_controller.dart';

enum SellerOrderListStatus { loading, ready, error }

class OrderActionResult {
  const OrderActionResult.success({this.warning})
    : isSuccess = true,
      message = null;

  const OrderActionResult.failure(this.message)
    : isSuccess = false,
      warning = null;

  final bool isSuccess;
  final String? message;
  final String? warning;
}

class SellerOrderListController extends GetxController {
  SellerOrderListController({
    OrderRepository? orderRepository,
    ProductRepository? productRepository,
    String? Function()? currentUidResolver,
    Future<bool> Function()? connectivityChecker,
    DateTime Function()? clock,
  }) : _orderRepository = orderRepository ?? Get.find<OrderRepository>(),
       _productRepository = productRepository ?? Get.find<ProductRepository>(),
       _currentUidResolver = currentUidResolver ?? _defaultUidResolver,
       _connectivityChecker =
           connectivityChecker ?? _defaultConnectivityChecker,
       _clock = clock ?? DateTime.now;

  static const Duration actionTimeout = Duration(seconds: 20);

  static const String offlineMessage =
      'Anda sedang offline. Perubahan tidak dapat disimpan.';
  static const String busyMessage =
      'Tunggu proses sebelumnya selesai terlebih dahulu.';
  static const String timeoutMessage =
      'Koneksi lambat. Perubahan mungkin belum tersimpan. '
      'Muat ulang daftar untuk memastikan.';
  static const String updateFailedMessage =
      'Gagal memperbarui pesanan. Periksa koneksi lalu coba lagi.';
  static const String notFoundMessage = 'Pesanan tidak ditemukan.';
  static const String noAccessMessage =
      'Anda tidak memiliki akses ke pesanan ini.';
  static const String sessionMessage =
      'Sesi akun tidak ditemukan. Silakan login ulang.';

  final OrderRepository _orderRepository;
  final ProductRepository _productRepository;
  final String? Function() _currentUidResolver;
  final Future<bool> Function() _connectivityChecker;
  final DateTime Function() _clock;

  // ID pesanan yang diterima dari navigasi notifikasi.
  String? _pendingOrderId;

  String? takePendingOrderId() {
    final id = _pendingOrderId;
    _pendingOrderId = null;
    return id;
  }

  static String? _defaultUidResolver() {
    return Get.find<AuthController>().currentUser.value?.uid;
  }

  static Future<bool> _defaultConnectivityChecker() {
    return Get.find<ConnectivityProvider>().isConnected;
  }

  final Rx<SellerOrderListStatus> status = SellerOrderListStatus.loading.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isRefreshing = false.obs;
  final RxnString refreshError = RxnString();

  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final Rxn<SellerOrderStatus> statusFilter = Rxn<SellerOrderStatus>();
  final RxnString busyOrderId = RxnString();

  bool _isFetching = false;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    if (args is Map) {
      _pendingOrderId = args['openOrderId'] as String?;
    }
  }

  List<OrderModel> get filteredOrders {
    final filter = statusFilter.value;

    if (filter == null) {
      return orders.toList();
    }

    return orders
        .where((order) => SellerOrderStatus.fromCode(order.status) == filter)
        .toList();
  }

  int countFor(SellerOrderStatus? filter) {
    if (filter == null) {
      return orders.length;
    }

    return orders
        .where((order) => SellerOrderStatus.fromCode(order.status) == filter)
        .length;
  }

  List<SellerOrderStatus> nextActionsFor(OrderModel order) {
    final current = SellerOrderStatus.fromCode(order.status);

    if (order.cancellationStatus == 'requested') {
      return current.nextStatuses
          .where((target) => target != SellerOrderStatus.cancelled)
          .toList();
    }

    return current.nextStatuses;
  }

  bool hasPendingCancellation(OrderModel order) {
    return order.cancellationStatus == 'requested';
  }

  bool canRespondToCancellation(OrderModel order) {
    return hasPendingCancellation(order) &&
        ['pending', 'processing'].contains(order.status);
  }

  void setFilter(SellerOrderStatus? filter) {
    statusFilter.value = filter;
  }

  @override
  void onReady() {
    super.onReady();
    unawaited(loadOrders());
  }

  Future<void> retry() => loadOrders();

  Future<void> refreshOrders() => loadOrders(silent: true);

  Future<void> loadOrders({bool silent = false}) async {
    if (_isFetching) return;

    _isFetching = true;

    final keepContent = silent && status.value == SellerOrderListStatus.ready;

    refreshError.value = null;

    if (keepContent) {
      isRefreshing.value = true;
    } else {
      status.value = SellerOrderListStatus.loading;
    }

    try {
      final uid = _currentUidResolver();

      if (uid == null || uid.isEmpty) {
        _fail(sessionMessage, keepContent);
        return;
      }

      final loaded = await _orderRepository.getOrdersBySeller(uid);

      if (isClosed) return;

      orders.assignAll([...loaded]..sort(_compareNewestFirst));
      errorMessage.value = '';
      refreshError.value = null;
      status.value = SellerOrderListStatus.ready;
    } catch (e) {
      debugPrint('Seller order list: gagal memuat: $e');

      if (!isClosed) {
        _fail(
          'Gagal memuat pesanan. Periksa koneksi lalu coba lagi.',
          keepContent,
        );
      }
    } finally {
      _isFetching = false;

      if (!isClosed) {
        isRefreshing.value = false;
      }
    }
  }

  Future<OrderActionResult> changeStatus(
    OrderModel order,
    SellerOrderStatus target, {
    bool restoreStock = true,
  }) async {
    if (busyOrderId.value != null) {
      return const OrderActionResult.failure(busyMessage);
    }

    busyOrderId.value = order.id;

    try {
      final uid = _currentUidResolver();

      if (uid == null || uid.isEmpty) {
        return const OrderActionResult.failure(sessionMessage);
      }

      if (!await _isOnline()) {
        return const OrderActionResult.failure(offlineMessage);
      }

      final latest = await _orderRepository
          .getOrderById(order.id)
          .timeout(actionTimeout);

      if (latest == null) {
        orders.removeWhere((item) => item.id == order.id);
        return const OrderActionResult.failure(notFoundMessage);
      }

      if (latest.sellerId != uid) {
        return const OrderActionResult.failure(noAccessMessage);
      }

      if (target == SellerOrderStatus.cancelled &&
          latest.cancellationStatus == 'requested') {
        _replaceInList(latest);

        return const OrderActionResult.failure(
          'Buyer sudah mengajukan pembatalan. '
          'Silakan setujui atau tolak pengajuan tersebut.',
        );
      }

      final current = SellerOrderStatus.fromCode(latest.status);

      if (!current.canTransitionTo(target)) {
        _replaceInList(latest);

        return OrderActionResult.failure(
          'Status pesanan sudah "${current.label}". '
          'Aksi "${target.actionLabel}" tidak dapat dilakukan.',
        );
      }

      await _orderRepository
          .updateOrderStatus(orderId: latest.id, status: target.code)
          .timeout(actionTimeout);

      final updated = _copyOrder(
        latest,
        status: target.code,
        updatedAt: _clock(),
      );

      _replaceInList(updated);

      final notificationMessages = {
        'processing': (
          title: 'Pesanan Sedang Diproses',
          body: 'Penjual mulai memproses pesanan kamu.',
        ),
        'shipped': (
          title: 'Pesanan Telah Dikirim',
          body: 'Pesanan kamu sedang dalam perjalanan.',
        ),
        'completed': (
          title: 'Pesanan Selesai',
          body: 'Pesanan kamu telah diselesaikan oleh penjual.',
        ),
        'cancelled': (
          title: 'Pesanan Dibatalkan',
          body: 'Penjual membatalkan pesanan kamu.',
        ),
      };

      final message = notificationMessages[target.code];

      if (message != null) {
        await _notifyBuyer(
          order: updated,
          title: message.title,
          body: message.body,
          type: 'order_status',
        );
      }

      if (target == SellerOrderStatus.cancelled && restoreStock) {
        final warning = await _restoreStock(latest, uid);
        return OrderActionResult.success(warning: warning);
      }

      return const OrderActionResult.success();
    } on TimeoutException catch (e) {
      debugPrint('Seller order list: aksi timeout: $e');
      return const OrderActionResult.failure(timeoutMessage);
    } catch (e) {
      debugPrint('Seller order list: aksi gagal: $e');
      return const OrderActionResult.failure(updateFailedMessage);
    } finally {
      if (!isClosed) {
        busyOrderId.value = null;
      }
    }
  }

  Future<OrderActionResult> respondToCancellation(
    OrderModel order, {
    required bool approved,
  }) async {
    if (busyOrderId.value != null) {
      return const OrderActionResult.failure(busyMessage);
    }

    busyOrderId.value = order.id;

    try {
      final uid = _currentUidResolver();

      if (uid == null || uid.isEmpty) {
        return const OrderActionResult.failure(sessionMessage);
      }

      if (!await _isOnline()) {
        return const OrderActionResult.failure(offlineMessage);
      }

      final latest = await _orderRepository
          .getOrderById(order.id)
          .timeout(actionTimeout);

      if (latest == null) {
        orders.removeWhere((item) => item.id == order.id);
        return const OrderActionResult.failure(notFoundMessage);
      }

      if (latest.sellerId != uid) {
        return const OrderActionResult.failure(noAccessMessage);
      }

      if (latest.cancellationStatus != 'requested') {
        _replaceInList(latest);

        return const OrderActionResult.failure(
          'Permintaan pembatalan sudah diproses atau tidak tersedia.',
        );
      }

      if (!['pending', 'processing'].contains(latest.status)) {
        _replaceInList(latest);

        return const OrderActionResult.failure(
          'Status pesanan sudah berubah. '
          'Permintaan tidak dapat diproses.',
        );
      }

      await _orderRepository
          .respondToCancellation(orderId: latest.id, approved: approved)
          .timeout(actionTimeout);

      final now = _clock();

      final updated = _copyOrder(
        latest,
        status: approved ? 'cancelled' : latest.status,
        updatedAt: now,
        cancellationStatus: approved ? 'approved' : 'rejected',
        cancellationRespondedAt: now,
      );

      _replaceInList(updated);

      await _notifyBuyer(
        order: updated,
        title: approved
            ? 'Pembatalan Pesanan Disetujui'
            : 'Pembatalan Pesanan Ditolak',
        body: approved
            ? 'Penjual menyetujui pembatalan pesanan kamu.'
            : 'Penjual menolak pengajuan pembatalan pesanan kamu.',
        type: 'cancellation_update',
      );

      if (approved) {
        final warning = await _restoreStock(latest, uid);
        return OrderActionResult.success(warning: warning);
      }

      return const OrderActionResult.success();
    } on TimeoutException catch (e) {
      debugPrint('Seller order list: respons pembatalan timeout: $e');
      return const OrderActionResult.failure(timeoutMessage);
    } catch (e) {
      debugPrint('Seller order list: respons pembatalan gagal: $e');
      return const OrderActionResult.failure(updateFailedMessage);
    } finally {
      if (!isClosed) {
        busyOrderId.value = null;
      }
    }
  }

  Future<void> _notifyBuyer({
    required OrderModel order,
    required String title,
    required String body,
    required String type,
  }) async {
    try {
      final now = _clock();

      await Get.find<NotificationRepository>()
          .createNotification(
            uid: order.buyerId,
            notification: NotificationModel(
              id: 'buyer_${order.id}_${now.microsecondsSinceEpoch}',
              title: title,
              body: body,
              type: type,
              targetRole: 'buyer',
              referenceId: order.id,
              isRead: false,
              createdAt: now,
            ),
          )
          .timeout(actionTimeout);
    } catch (e) {
      debugPrint('SELLER ORDER NOTIFICATION ERROR (${order.buyerId}): $e');
    }
  }

  Future<String?> _restoreStock(OrderModel order, String uid) async {
    final quantities = <String, int>{};
    final names = <String, String>{};

    for (final item in order.items) {
      if (item.quantity <= 0) continue;

      quantities.update(
        item.productId,
        (quantity) => quantity + item.quantity,
        ifAbsent: () => item.quantity,
      );

      names[item.productId] = item.productName;
    }

    final failedNames = <String>[];

    for (final entry in quantities.entries) {
      final name = names[entry.key] ?? entry.key;

      try {
        final product = await _productRepository
            .getProductById(entry.key)
            .timeout(actionTimeout);

        if (product == null || product.sellerId != uid) {
          failedNames.add(name);
          continue;
        }

        final restored = min(
          product.stock + entry.value,
          ProductFormValidator.maxStock,
        );

        await _productRepository
            .updateProduct(
              ProductModel(
                id: product.id,
                sellerId: product.sellerId,
                storeId: product.storeId,
                name: product.name,
                description: product.description,
                price: product.price,
                stock: restored,
                imageUrls: product.imageUrls,
                categoryId: product.categoryId,
                isActive: product.isActive,
                createdAt: product.createdAt,
                updatedAt: _clock(),
              ),
            )
            .timeout(actionTimeout);
      } catch (e) {
        debugPrint('Seller order list: stok $name gagal dikembalikan: $e');
        failedNames.add(name);
      }
    }

    if (failedNames.isEmpty) return null;

    return 'Pesanan dibatalkan, tetapi stok untuk '
        '${failedNames.join(', ')} gagal dikembalikan. '
        'Perbarui stok secara manual di Kelola Produk.';
  }

  void _replaceInList(OrderModel updated) {
    final index = orders.indexWhere((item) => item.id == updated.id);

    if (index == -1) return;

    orders[index] = updated;
  }

  static OrderModel _copyOrder(
    OrderModel order, {
    String? status,
    DateTime? updatedAt,
    String? cancellationStatus,
    DateTime? cancellationRespondedAt,
  }) {
    return OrderModel(
      id: order.id,
      checkoutId: order.checkoutId,
      buyerId: order.buyerId,
      sellerId: order.sellerId,
      storeId: order.storeId,
      items: order.items,
      subtotal: order.subtotal,
      total: order.total,
      shippingAddress: order.shippingAddress,
      status: status ?? order.status,
      createdAt: order.createdAt,
      updatedAt: updatedAt ?? order.updatedAt,
      cancellationStatus: cancellationStatus ?? order.cancellationStatus,
      cancellationReason: order.cancellationReason,
      cancellationRequestedAt: order.cancellationRequestedAt,
      cancellationRespondedAt:
          cancellationRespondedAt ?? order.cancellationRespondedAt,
    );
  }

  void _fail(String message, bool keepContent) {
    if (keepContent) {
      refreshError.value = message;
    } else {
      errorMessage.value = message;
      status.value = SellerOrderListStatus.error;
    }
  }

  Future<bool> _isOnline() async {
    try {
      return await _connectivityChecker();
    } catch (e) {
      debugPrint('Seller order list: cek koneksi gagal: $e');
      return true;
    }
  }

  static int _compareNewestFirst(OrderModel a, OrderModel b) {
    final aDate = a.createdAt;
    final bDate = b.createdAt;

    if (aDate == null && bDate == null) {
      return a.id.compareTo(b.id);
    }

    if (aDate == null) return 1;
    if (bDate == null) return -1;

    return bDate.compareTo(aDate);
  }
}
