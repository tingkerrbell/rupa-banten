
import 'dart:async';

import 'package:get/get.dart';
import 'package:flutter/foundation.dart';

import '../../../core/services/cart_sync_service.dart';
import '../../../data/models/cart_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/providers/local/sqlite_provider.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../presentation/controller/auth_controller.dart';

class CartLine {
  CartLine(this.item, this.product);

  final CartItemModel item;
  final ProductModel? product;

  num get subtotal => (product?.price ?? 0) * item.quantity;
}

class CartController extends GetxController {
  final _sqlite = Get.find<SQLiteProvider>();
  final _productRepo = Get.find<ProductRepository>();
  final _auth = Get.find<AuthController>();

  final lines = <CartLine>[].obs;
  final selectedProductIds = <String>{}.obs;
  final isLoading = true.obs;
  final error = ''.obs;

  bool _selectionInitialized = false;

  String? get _uid => _auth.currentUser.value?.uid;

  num get total =>
      lines.fold<num>(0, (sum, line) => sum + line.subtotal);

  num get selectedTotal => lines
      .where((line) => isSelected(line))
      .fold<num>(0, (sum, line) => sum + line.subtotal);

  int get selectedCount => selectedProductIds.length;

  bool get isAllSelected =>
      lines.isNotEmpty && lines.every(isSelected);

  bool isSelected(CartLine line) =>
      selectedProductIds.contains(line.item.productId);

  void toggleSelection(CartLine line, bool? value) {
    final id = line.item.productId;

    if (value == true) {
      selectedProductIds.add(id);
    } else {
      selectedProductIds.remove(id);
    }
  }

  void selectAll() {
    selectedProductIds.addAll(
      lines.map((line) => line.item.productId),
    );
  }

  void clearSelection() {
    selectedProductIds.clear();
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({bool silent = false}) async {
    final uid = _uid;

    if (uid == null) {
      lines.clear();
      selectedProductIds.clear();
      _selectionInitialized = false;
      isLoading.value = false;
      return;
    }

    if (!silent) isLoading.value = true;
    error.value = '';

    try {
      final previousIds = lines
          .map((line) => line.item.productId)
          .toSet();

      final items = await _sqlite.getCartItems(uid);
      final result = <CartLine>[];

      for (final item in items) {
        result.add(
          CartLine(
            item,
            await _productRepo.getProductById(item.productId),
          ),
        );
      }

      final currentIds = result
          .map((line) => line.item.productId)
          .toSet();

      if (!_selectionInitialized) {
        selectedProductIds.addAll(currentIds);
        _selectionInitialized = true;
      } else {
        selectedProductIds.removeWhere(
          (id) => !currentIds.contains(id),
        );

        final newlyAddedIds = currentIds.difference(previousIds);
        selectedProductIds.addAll(newlyAddedIds);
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

    await _sqlite.removeCartItem(
      buyerId: uid,
      productId: line.item.productId,
    );

    unawaited(Get.find<CartSyncService>().syncCart(uid));
    await load(silent: true);
  }
}
