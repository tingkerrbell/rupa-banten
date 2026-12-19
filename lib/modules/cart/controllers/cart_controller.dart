import 'dart:async';

import 'package:get/get.dart';
import 'package:flutter/foundation.dart';

import '../../../core/services/cart_sync_service.dart';
import '../../../data/models/cart_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/providers/local/sqlite_provider.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../presentation/controller/auth_controller.dart';

/// Satu baris keranjang = data keranjang + data produknya.
class CartLine {
  CartLine(this.item, this.product);

  final CartItemModel item;
  final ProductModel? product; // null jika produk sudah dihapus

  num get subtotal => (product?.price ?? 0) * item.quantity;
}

class CartController extends GetxController {
  final _sqlite = Get.find<SQLiteProvider>();
  final _productRepo = Get.find<ProductRepository>();
  final _auth = Get.find<AuthController>();

  final lines = <CartLine>[].obs;
  final isLoading = true.obs;
  final error = ''.obs;

  String? get _uid => _auth.currentUser.value?.uid;

  num get total => lines.fold<num>(0, (sum, l) => sum + l.subtotal);

  @override
  void onInit() {
    super.onInit();
    load();
  }

  // silent = true: tidak menampilkan loading (dipakai setelah ubah/hapus)
  Future<void> load({bool silent = false}) async {
    final uid = _uid;
    if (uid == null) {
      lines.clear();
      isLoading.value = false;
      return;
    }
    if (!silent) isLoading.value = true;
    error.value = '';
    try {
      final items = await _sqlite.getCartItems(uid);
      final result = <CartLine>[];
      for (final item in items) {
        result.add(CartLine(item, await _productRepo.getProductById(item.productId)));
      }
      lines.assignAll(result);
    } catch (e, st) {
      debugPrint('CART ERROR: $e\n$st');
      error.value = 'Gagal memuat keranjang.';
    }
    isLoading.value = false;
  }

  Future<void> ubahJumlah(CartLine line, int jumlahBaru) async {
    final uid = _uid;
    if (uid == null) return;
    final stok = line.product?.stock ?? 0;
    if (jumlahBaru < 1) return;
    if (jumlahBaru > stok) {
      Get.snackbar('Stok tidak cukup', 'Stok tersedia $stok.');
      return;
    }
    await _sqlite.updateCartItemQuantity(
      buyerId: uid,
      productId: line.item.productId,
      quantity: jumlahBaru,
    );
    unawaited(Get.find<CartSyncService>().syncCart(uid));
    await load(silent: true);
  }

  Future<void> hapus(CartLine line) async {
    final uid = _uid;
    if (uid == null) return;
    await _sqlite.removeCartItem(buyerId: uid, productId: line.item.productId);
    unawaited(Get.find<CartSyncService>().syncCart(uid));
    await load(silent: true);
  }
}