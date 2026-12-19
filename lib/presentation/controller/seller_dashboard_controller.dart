import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../data/models/order_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/store_model.dart';
import '../../data/repositories/order_repository.dart';
import '../views/seller/utils/seller_order_status.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/store_repository.dart';
import 'auth_controller.dart';

/// Kondisi layar Seller Dashboard.
enum SellerDashboardStatus { loading, noStore, ready, error }

/// Controller Seller Dashboard (read-only).
///
/// Hanya membaca data lewat repository yang sudah ada di InitialBinding.
/// Tidak memanggil Firestore/Supabase secara langsung.
class SellerDashboardController extends GetxController {
  SellerDashboardController({
    StoreRepository? storeRepository,
    ProductRepository? productRepository,
    OrderRepository? orderRepository,
    String? Function()? currentUidResolver,
  }) : _storeRepository = storeRepository ?? Get.find<StoreRepository>(),
       _productRepository = productRepository ?? Get.find<ProductRepository>(),
       _orderRepository = orderRepository ?? Get.find<OrderRepository>(),
       _currentUidResolver = currentUidResolver ?? _defaultUidResolver;

  static const int recentOrderLimit = 5;

  final StoreRepository _storeRepository;
  final ProductRepository _productRepository;
  final OrderRepository _orderRepository;
  final String? Function() _currentUidResolver;

  static String? _defaultUidResolver() {
    return Get.find<AuthController>().currentUser.value?.uid;
  }

  // State layar.
  final Rx<SellerDashboardStatus> status = SellerDashboardStatus.loading.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isRefreshing = false.obs;

  /// Pesan error saat refresh gagal tetapi data lama masih ditampilkan.
  final RxnString refreshError = RxnString();

  // Data.
  final Rxn<StoreModel> store = Rxn<StoreModel>();
  final RxInt productCount = 0.obs;
  final RxInt pendingOrderCount = 0.obs;
  final RxInt totalOrderCount = 0.obs;
  final RxList<OrderModel> recentOrders = <OrderModel>[].obs;

  // Penanda kegagalan sebagian (toko berhasil dimuat, bagian lain gagal).
  final RxBool productsLoadFailed = false.obs;
  final RxBool ordersLoadFailed = false.obs;

  bool _isFetching = false;

  String get storeName => store.value?.name ?? '';

  @override
  void onReady() {
    super.onReady();
    unawaited(loadDashboard());
  }

  /// Muat ulang dengan layar loading (dipakai tombol "Coba Lagi").
  Future<void> retry() => loadDashboard();

  /// Muat ulang tanpa mengganti layar (dipakai pull-to-refresh).
  Future<void> refreshDashboard() => loadDashboard(silent: true);

  Future<void> loadDashboard({bool silent = false}) async {
    if (_isFetching) return;
    _isFetching = true;

    final keepContent = silent && status.value == SellerDashboardStatus.ready;
    refreshError.value = null;

    if (keepContent) {
      isRefreshing.value = true;
    } else {
      status.value = SellerDashboardStatus.loading;
    }

    try {
      final uid = _currentUidResolver();

      if (uid == null || uid.isEmpty) {
        _fail('Sesi akun tidak ditemukan. Silakan login ulang.', keepContent);
        return;
      }

      final loadedStore = await _storeRepository.getStoreByOwnerId(uid);
      if (isClosed) return;

      if (loadedStore == null) {
        _resetData();
        status.value = SellerDashboardStatus.noStore;
        return;
      }

      final (products, orders) = await (
        _loadOrNull<ProductModel>(
          () => _productRepository.getProductsBySeller(uid),
          'produk',
        ),
        _loadOrNull<OrderModel>(
          () => _orderRepository.getOrdersBySeller(uid),
          'pesanan',
        ),
      ).wait;
      if (isClosed) return;

      if (products == null && orders == null) {
        _fail(
          'Gagal memuat dashboard. Periksa koneksi lalu coba lagi.',
          keepContent,
        );
        return;
      }

      store.value = loadedStore;

      productsLoadFailed.value = products == null;
      productCount.value = products?.length ?? 0;

      ordersLoadFailed.value = orders == null;
      if (orders == null) {
        totalOrderCount.value = 0;
        pendingOrderCount.value = 0;
        recentOrders.clear();
      } else {
        totalOrderCount.value = orders.length;
        pendingOrderCount.value = orders
            .where(
              (order) =>
                  SellerOrderStatus.fromCode(order.status) ==
                  SellerOrderStatus.pending,
            )
            .length;

        final sorted = [...orders]..sort(_compareNewestFirst);
        recentOrders.assignAll(sorted.take(recentOrderLimit));
      }

      status.value = SellerDashboardStatus.ready;
    } catch (e) {
      debugPrint('Seller dashboard load error: $e');
      if (!isClosed) {
        _fail(
          'Gagal memuat dashboard. Periksa koneksi lalu coba lagi.',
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

  /// Menjalankan pemuatan daftar; mengembalikan null jika gagal agar
  /// kegagalan satu bagian tidak menggagalkan seluruh dashboard.
  Future<List<T>?> _loadOrNull<T>(
    Future<List<T>> Function() action,
    String label,
  ) async {
    try {
      return await action();
    } catch (e) {
      debugPrint('Seller dashboard: gagal memuat $label: $e');
      return null;
    }
  }

  void _fail(String message, bool keepContent) {
    if (keepContent) {
      refreshError.value = message;
    } else {
      errorMessage.value = message;
      status.value = SellerDashboardStatus.error;
    }
  }

  void _resetData() {
    store.value = null;
    productCount.value = 0;
    pendingOrderCount.value = 0;
    totalOrderCount.value = 0;
    recentOrders.clear();
    productsLoadFailed.value = false;
    ordersLoadFailed.value = false;
  }

  /// Terbaru lebih dulu; pesanan tanpa tanggal ditempatkan paling akhir.
  static int _compareNewestFirst(OrderModel a, OrderModel b) {
    final aDate = a.createdAt;
    final bDate = b.createdAt;

    if (aDate == null && bDate == null) return 0;
    if (aDate == null) return 1;
    if (bDate == null) return -1;

    return bDate.compareTo(aDate);
  }
}
