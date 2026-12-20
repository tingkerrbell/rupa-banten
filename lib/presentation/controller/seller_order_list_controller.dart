import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../data/models/order_model.dart';
import '../../data/models/product_model.dart';
import '../../data/providers/local/connectivity_plus.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/product_repository.dart';
import '../views/seller/utils/product_form_validator.dart';
import '../views/seller/utils/seller_order_status.dart';
import 'auth_controller.dart';

/// Kondisi layar daftar pesanan seller.
enum SellerOrderListStatus { loading, ready, error }

/// Hasil aksi ubah status pesanan.
class OrderActionResult {
  const OrderActionResult.success({this.warning})
    : isSuccess = true,
      message = null;
  const OrderActionResult.failure(this.message)
    : isSuccess = false,
      warning = null;

  final bool isSuccess;

  /// Pesan Indonesia bila gagal.
  final String? message;

  /// Bila status berhasil berubah tetapi ada hal yang perlu diketahui seller
  /// (mis. stok gagal dikembalikan).
  final String? warning;
}

/// Controller daftar dan pemrosesan pesanan seller.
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
      'Gagal memperbarui status pesanan. Periksa koneksi lalu coba lagi.';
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

  static String? _defaultUidResolver() {
    return Get.find<AuthController>().currentUser.value?.uid;
  }

  static Future<bool> _defaultConnectivityChecker() {
    return Get.find<ConnectivityProvider>().isConnected;
  }

  // State layar.
  final Rx<SellerOrderListStatus> status = SellerOrderListStatus.loading.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isRefreshing = false.obs;

  /// Pesan bila refresh gagal tetapi daftar lama masih ditampilkan.
  final RxnString refreshError = RxnString();

  // Data.
  final RxList<OrderModel> orders = <OrderModel>[].obs;

  /// Filter status. Null = semua pesanan.
  final Rxn<SellerOrderStatus> statusFilter = Rxn<SellerOrderStatus>();

  /// ID pesanan yang sedang diproses aksi. Null = tidak ada.
  final RxnString busyOrderId = RxnString();

  bool _isFetching = false;

  /// Pesanan sesuai filter. Panggil di dalam Obx agar reaktif.
  List<OrderModel> get filteredOrders {
    final filter = statusFilter.value;
    if (filter == null) return orders.toList();

    return orders
        .where((order) => SellerOrderStatus.fromCode(order.status) == filter)
        .toList();
  }

  /// Jumlah pesanan per status (null = semua). Panggil di dalam Obx.
  int countFor(SellerOrderStatus? filter) {
    if (filter == null) return orders.length;

    return orders
        .where((order) => SellerOrderStatus.fromCode(order.status) == filter)
        .length;
  }

  /// Aksi yang sah untuk pesanan ini (kosong bila status akhir/tidak dikenal).
  List<SellerOrderStatus> nextActionsFor(OrderModel order) {
    return SellerOrderStatus.fromCode(order.status).nextStatuses;
  }

  void setFilter(SellerOrderStatus? filter) {
    statusFilter.value = filter;
  }

  @override
  void onReady() {
    super.onReady();
    unawaited(loadOrders());
  }

  /// Muat ulang dengan layar loading (tombol "Coba Lagi").
  Future<void> retry() => loadOrders();

  /// Muat ulang tanpa mengganti layar (pull-to-refresh).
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

  // Ubah status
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

      // Selalu pakai data terbaru: status bisa sudah berubah dari perangkat
      // lain atau sejak daftar dimuat.
      final latest = await _orderRepository
          .getOrderById(order.id)
          .timeout(actionTimeout);

      if (latest == null) {
        orders.removeWhere((o) => o.id == order.id);
        return const OrderActionResult.failure(notFoundMessage);
      }
      if (latest.sellerId != uid) {
        return const OrderActionResult.failure(noAccessMessage);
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

      _replaceInList(_withStatus(latest, target.code, _clock()));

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

  /// Mengembalikan stok setiap produk pada pesanan yang dibatalkan.
  Future<String?> _restoreStock(OrderModel order, String uid) async {
    final quantities = <String, int>{};
    final names = <String, String>{};

    for (final item in order.items) {
      if (item.quantity <= 0) continue;

      quantities.update(
        item.productId,
        (qty) => qty + item.quantity,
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

        // Produk sudah dihapus: tidak ada stok yang perlu dikembalikan.
        if (product == null) continue;

        if (product.sellerId != uid) {
          failedNames.add(name);
          continue;
        }

        // Dibatasi sama dengan batas stok di rules.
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

    return 'Pesanan dibatalkan, tetapi stok untuk ${failedNames.join(', ')} '
        'gagal dikembalikan. Perbarui stok secara manual di Kelola Produk.';
  }

  
  void _replaceInList(OrderModel updated) {
    final index = orders.indexWhere((o) => o.id == updated.id);
    if (index == -1) return;
    orders[index] = updated;
  }

  /// OrderModel tidak punya copyWith, jadi salinan dibuat manual.
  static OrderModel _withStatus(
    OrderModel order,
    String statusCode,
    DateTime updatedAt,
  ) {
    return OrderModel(
      checkoutId: order.checkoutId,
      id: order.id,
      buyerId: order.buyerId,
      sellerId: order.sellerId,
      storeId: order.storeId,
      items: order.items,
      subtotal: order.subtotal,
      total: order.total,
      shippingAddress: order.shippingAddress,
      status: statusCode,
      createdAt: order.createdAt,
      updatedAt: updatedAt,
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

  /// Jika koneksi tidak bisa ditentukan, biarkan aksi dicoba.
  Future<bool> _isOnline() async {
    try {
      return await _connectivityChecker();
    } catch (e) {
      debugPrint('Seller order list: cek koneksi gagal: $e');
      return true;
    }
  }

  /// Terbaru lebih dulu; tanpa tanggal ditaruh paling akhir.
  static int _compareNewestFirst(OrderModel a, OrderModel b) {
    final aDate = a.createdAt;
    final bDate = b.createdAt;

    if (aDate == null && bDate == null) return a.id.compareTo(b.id);
    if (aDate == null) return 1;
    if (bDate == null) return -1;

    return bDate.compareTo(aDate);
  }
}