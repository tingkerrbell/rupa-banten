import 'dart:async';

import 'package:get/get.dart';
import 'package:flutter/foundation.dart';

import '../../../core/services/cart_sync_service.dart';
import '../../../data/models/cart_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/providers/local/sqlite_provider.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/store_repository.dart';
import '../../../presentation/controller/auth_controller.dart';
import '../../cart/controllers/cart_controller.dart';

class ProductController extends GetxController {
  final _productRepo = Get.find<ProductRepository>();
  final _storeRepo = Get.find<StoreRepository>();
  final _sqlite = Get.find<SQLiteProvider>();
  final _auth = Get.find<AuthController>();

  final product = Rxn<ProductModel>();
  final storeName = ''.obs;
  final quantity = 1.obs;
  final isLoading = true.obs;
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = '';
    try {
      final p = await _productRepo.getProductById(Get.arguments as String);
      if (p == null) {
        error.value = 'Produk tidak ditemukan.';
      } else {
        product.value = p;
        final store = await _storeRepo.getStoreById(p.storeId);
        storeName.value = store?.name ?? '';
      }
    } catch (_) {
      error.value = 'Gagal memuat produk.';
    }
    isLoading.value = false;
  }

  bool get bisaDibeli {
    final p = product.value;
    return p != null && p.isActive && p.stock > 0;
  }

  void tambah() {
    final p = product.value;
    if (p != null && quantity.value < p.stock) quantity.value++;
  }

  void kurang() {
    if (quantity.value > 1) quantity.value--;
  }

    Future<void> tambahKeKeranjang() async {
    final p = product.value;
    final user = _auth.currentUser.value;
    if (p == null || user == null) return;

    try {
      // Jumlah di keranjang + jumlah baru tidak boleh melebihi stok
      final items = await _sqlite.getCartItems(user.uid);
      final sudahAda = items
          .where((i) => i.productId == p.id)
          .fold<int>(0, (sum, i) => sum + i.quantity);
      if (sudahAda + quantity.value > p.stock) {
        Get.snackbar(
          'Stok tidak cukup',
          'Di keranjang sudah ada $sudahAda, stok tersedia ${p.stock}.',
        );
        return;
      }

      await _sqlite.addCartItem(
        buyerId: user.uid,
        item: CartItemModel(
          productId: p.id,
          storeId: p.storeId,
          quantity: quantity.value,
        ),
      );

      if (Get.isRegistered<CartController>()) {
        await Get.find<CartController>().load(silent: true);
      }

      if (Get.isRegistered<CartSyncService>()) {
        unawaited(Get.find<CartSyncService>().syncCart(user.uid));
      }

      Get.snackbar('Berhasil', 'Ditambahkan ke keranjang.');
    } catch (e, st) {
      debugPrint('CART ADD ERROR: $e\n$st');
      Get.snackbar('Gagal', 'Tidak bisa menambahkan ke keranjang.');
    }
  }
}