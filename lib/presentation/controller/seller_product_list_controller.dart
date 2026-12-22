import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../data/models/product_model.dart';
import '../../data/models/store_model.dart';
import '../../data/providers/local/connectivity_plus.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/store_repository.dart';
import '../views/seller/utils/product_form_validator.dart';
import '../views/seller/utils/product_photo_service.dart';
import 'auth_controller.dart';

/// Kondisi layar daftar produk seller.
enum SellerProductListStatus { loading, noStore, ready, error }

/// Hasil aksi pada satu produk (hapus, ubah stok, aktif/nonaktif).
class ProductActionResult {
  const ProductActionResult.success() : isSuccess = true, message = null;
  const ProductActionResult.failure(this.message) : isSuccess = false;

  final bool isSuccess;

  /// Pesan Indonesia untuk ditampilkan bila gagal.
  final String? message;
}

/// Controller daftar produk seller (Product Management).
class SellerProductListController extends GetxController {
  SellerProductListController({
    ProductRepository? productRepository,
    StoreRepository? storeRepository,
    String? Function()? currentUidResolver,
    Future<bool> Function()? connectivityChecker,
    DateTime Function()? clock,
    ProductPhotoService? photoService,
  }) : _productRepository = productRepository ?? Get.find<ProductRepository>(),
       _storeRepository = storeRepository ?? Get.find<StoreRepository>(),
       _currentUidResolver = currentUidResolver ?? _defaultUidResolver,
       _connectivityChecker =
           connectivityChecker ?? _defaultConnectivityChecker,
       _clock = clock ?? DateTime.now,
       _photoService = photoService ?? ProductPhotoService();

  static const Duration actionTimeout = Duration(seconds: 20);

  static const String offlineMessage =
      'Anda sedang offline. Perubahan tidak dapat disimpan.';
  static const String busyMessage =
      'Tunggu proses sebelumnya selesai terlebih dahulu.';
  static const String timeoutMessage =
      'Koneksi lambat. Perubahan mungkin belum tersimpan. '
      'Muat ulang daftar untuk memastikan.';
  static const String deleteFailedMessage =
      'Gagal menghapus produk. Periksa koneksi lalu coba lagi.';
  static const String updateFailedMessage =
      'Gagal memperbarui produk. Periksa koneksi lalu coba lagi.';
  static const String notFoundMessage =
      'Produk tidak ditemukan. Mungkin sudah dihapus.';
  static const String noAccessMessage =
      'Anda tidak memiliki akses ke produk ini.';
  static const String sessionMessage =
      'Sesi akun tidak ditemukan. Silakan login ulang.';

  final ProductRepository _productRepository;
  final StoreRepository _storeRepository;
  final String? Function() _currentUidResolver;
  final Future<bool> Function() _connectivityChecker;
  final DateTime Function() _clock;
  final ProductPhotoService _photoService;

  static String? _defaultUidResolver() {
    return Get.find<AuthController>().currentUser.value?.uid;
  }

  static Future<bool> _defaultConnectivityChecker() {
    return Get.find<ConnectivityProvider>().isConnected;
  }

  // State layar.
  final Rx<SellerProductListStatus> status =
      SellerProductListStatus.loading.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isRefreshing = false.obs;

  /// Pesan bila refresh gagal tetapi daftar lama masih ditampilkan.
  final RxnString refreshError = RxnString();

  // Data.
  final Rxn<StoreModel> store = Rxn<StoreModel>();
  final RxList<ProductModel> products = <ProductModel>[].obs;

  /// ID produk yang sedang diproses aksi (hapus/ubah). Null = tidak ada.
  final RxnString busyProductId = RxnString();

  bool _isFetching = false;

  int get totalCount => products.length;

  @override
  void onReady() {
    super.onReady();
    unawaited(loadProducts());
  }

  /// Muat ulang dengan layar loading (tombol "Coba Lagi").
  Future<void> retry() => loadProducts();

  /// Muat ulang tanpa mengganti layar (pull-to-refresh / setelah form).
  Future<void> refreshProducts() => loadProducts(silent: true);

  Future<void> loadProducts({bool silent = false}) async {
    if (_isFetching) return;
    _isFetching = true;

    final keepContent = silent && status.value == SellerProductListStatus.ready;
    refreshError.value = null;

    if (keepContent) {
      isRefreshing.value = true;
    } else {
      status.value = SellerProductListStatus.loading;
    }

    try {
      final uid = _currentUidResolver();

      if (uid == null || uid.isEmpty) {
        _fail(sessionMessage, keepContent);
        return;
      }

      final loadedStore = await _storeRepository.getStoreByOwnerId(uid);
      if (isClosed) return;

      if (loadedStore == null) {
        store.value = null;
        products.clear();
        status.value = SellerProductListStatus.noStore;
        return;
      }

      final loaded = await _productRepository.getProductsBySeller(uid);
      if (isClosed) return;

      store.value = loadedStore;
      products.assignAll([...loaded]..sort(_compareNewestFirst));
      status.value = SellerProductListStatus.ready;
    } catch (e) {
      debugPrint('Seller product list: gagal memuat: $e');
      if (!isClosed) {
        _fail(
          'Gagal memuat produk. Periksa koneksi lalu coba lagi.',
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

  // Aksi per produk

  /// Menghapus dokumen produk, lalu membersihkan file fotonya (best-effort).
  Future<ProductActionResult> deleteProduct(ProductModel product) {
    return _runAction(
      productId: product.id,
      failureMessage: deleteFailedMessage,
      action: () async {
        await _productRepository
            .deleteProduct(product.id)
            .timeout(actionTimeout);

        products.removeWhere((p) => p.id == product.id);

        // Pembersihan foto tidak boleh menggagalkan hapus produk. Hanya file
        // di folder UID sendiri yang dihapus; kegagalan ditoleransi.
        final uid = _currentUidResolver();
        if (uid != null && uid.isNotEmpty) {
          for (final url in product.imageUrls) {
            unawaited(_photoService.deleteByUrl(url, ownerUid: uid));
          }
        }

        return const ProductActionResult.success();
      },
    );
  }

  /// Mengubah stok dari teks input. Validasi memakai [ProductFormValidator].
  Future<ProductActionResult> updateStock(
    ProductModel product,
    String stockText,
  ) async {
    final error = ProductFormValidator.validateStock(stockText);
    final stock = ProductFormValidator.parseStock(stockText);

    if (error != null || stock == null) {
      return ProductActionResult.failure(error ?? 'Stok tidak valid.');
    }

    return _updateLatest(product.id, stock: stock);
  }

  /// Menampilkan atau menyembunyikan produk dari katalog pembeli.
  Future<ProductActionResult> setActive(ProductModel product, bool isActive) {
    return _updateLatest(product.id, isActive: isActive);
  }

  /// Ambil data produk terbaru, terapkan perubahan, lalu tulis model penuh.
  /// Mengambil data terbaru mencegah menimpa stok yang baru dikurangi
  /// oleh checkout pembeli.
  Future<ProductActionResult> _updateLatest(
    String productId, {
    int? stock,
    bool? isActive,
  }) {
    return _runAction(
      productId: productId,
      failureMessage: updateFailedMessage,
      action: () async {
        final uid = _currentUidResolver();
        if (uid == null || uid.isEmpty) {
          return const ProductActionResult.failure(sessionMessage);
        }

        final latest = await _productRepository
            .getProductById(productId)
            .timeout(actionTimeout);

        if (latest == null) {
          products.removeWhere((p) => p.id == productId);
          return const ProductActionResult.failure(notFoundMessage);
        }
        if (latest.sellerId != uid) {
          return const ProductActionResult.failure(noAccessMessage);
        }

        final stockUnchanged = stock == null || stock == latest.stock;
        final activeUnchanged = isActive == null || isActive == latest.isActive;

        if (stockUnchanged && activeUnchanged) {
          _replaceInList(latest);
          return const ProductActionResult.success();
        }

        final updated = ProductModel(
          id: latest.id,
          sellerId: latest.sellerId,
          storeId: latest.storeId,
          name: latest.name,
          description: latest.description,
          price: latest.price,
          stock: stock ?? latest.stock,
          imageUrls: latest.imageUrls,
          categoryId: latest.categoryId,
          isActive: isActive ?? latest.isActive,
          createdAt: latest.createdAt,
          updatedAt: _clock(),
        );

        await _productRepository.updateProduct(updated).timeout(actionTimeout);

        _replaceInList(updated);
        return const ProductActionResult.success();
      },
    );
  }

  /// Menjalankan aksi dengan: satu aksi pada satu waktu, pengecekan koneksi,
  /// dan penanganan error/timeout yang seragam.
  Future<ProductActionResult> _runAction({
    required String productId,
    required String failureMessage,
    required Future<ProductActionResult> Function() action,
  }) async {
    if (busyProductId.value != null) {
      return const ProductActionResult.failure(busyMessage);
    }

    busyProductId.value = productId;

    try {
      if (!await _isOnline()) {
        return const ProductActionResult.failure(offlineMessage);
      }

      return await action();
    } on TimeoutException catch (e) {
      debugPrint('Seller product list: aksi timeout: $e');
      return const ProductActionResult.failure(timeoutMessage);
    } catch (e) {
      debugPrint('Seller product list: aksi gagal: $e');
      return ProductActionResult.failure(failureMessage);
    } finally {
      if (!isClosed) {
        busyProductId.value = null;
      }
    }
  }

  void _replaceInList(ProductModel updated) {
    final index = products.indexWhere((p) => p.id == updated.id);
    if (index == -1) return;
    products[index] = updated;
  }

  void _fail(String message, bool keepContent) {
    if (keepContent) {
      refreshError.value = message;
    } else {
      errorMessage.value = message;
      status.value = SellerProductListStatus.error;
    }
  }

  /// Jika koneksi tidak bisa ditentukan, biarkan aksi dicoba.
  Future<bool> _isOnline() async {
    try {
      return await _connectivityChecker();
    } catch (e) {
      debugPrint('Seller product list: cek koneksi gagal: $e');
      return true;
    }
  }

  /// Terbaru lebih dulu; tanpa tanggal ditaruh paling akhir.
  static int _compareNewestFirst(ProductModel a, ProductModel b) {
    final aDate = a.createdAt;
    final bDate = b.createdAt;

    if (aDate == null && bDate == null) return a.name.compareTo(b.name);
    if (aDate == null) return 1;
    if (bDate == null) return -1;

    return bDate.compareTo(aDate);
  }
}
