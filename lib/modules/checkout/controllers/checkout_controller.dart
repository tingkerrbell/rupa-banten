import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/cart_sync_service.dart';
import '../../../data/models/cart_model.dart';
import '../../../data/models/checkout_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/providers/local/connectivity_plus.dart';
import '../../../data/providers/local/sqlite_provider.dart';
import '../../../data/repositories/checkout_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../presentation/controller/auth_controller.dart';
import '../../cart/controllers/cart_controller.dart'; // untuk CartLine

class CheckoutException implements Exception {
  CheckoutException(this.message);
  final String message;
}

class CheckoutController extends GetxController {
  final _sqlite = Get.find<SQLiteProvider>();
  final _productRepo = Get.find<ProductRepository>();
  final _orderRepo = Get.find<OrderRepository>();
  final _checkoutRepo = Get.find<CheckoutRepository>();
  final _connectivity = Get.find<ConnectivityProvider>();
  final _auth = Get.find<AuthController>();

  final alamat = TextEditingController();
  final lines = <CartLine>[].obs;
  final isLoading = true.obs;
  final isSubmitting = false.obs;

  num get total => lines.fold<num>(0, (sum, l) => sum + l.subtotal);

  @override
  void onInit() {
    super.onInit();
    loadRingkasan();
  }

  @override
  void onClose() {
    alamat.dispose();
    super.onClose();
  }

  Future<void> loadRingkasan() async {
    isLoading.value = true;
    try {
      final items = await _sqlite.getCartItems(_auth.currentUser.value!.uid);
      final result = <CartLine>[];
      for (final item in items) {
        result.add(CartLine(item, await _productRepo.getProductById(item.productId)));
      }
      lines.assignAll(result);
    } catch (_) {
      Get.snackbar('Gagal', 'Ringkasan pesanan tidak dapat dimuat.');
    }
    isLoading.value = false;
  }

  Future<void> buatPesanan() async {
    final user = _auth.currentUser.value;
    if (user == null) return;

    if (alamat.text.trim().isEmpty) {
      Get.snackbar('Alamat kosong', 'Isi alamat pengiriman dulu.');
      return;
    }
    if (!await _connectivity.isConnected) {
      Get.snackbar('Offline', 'Checkout membutuhkan koneksi internet.');
      return;
    }

    isSubmitting.value = true;
    try {
      final items = await _sqlite.getCartItems(user.uid);
      if (items.isEmpty) throw CheckoutException('Keranjang kosong.');

      // 1. Ambil data produk TERBARU, lalu validasi (harga & stok bisa berubah)
      final produk = <String, ProductModel>{};
      for (final item in items) {
        final p = await _productRepo.getProductById(item.productId);
        if (p == null || !p.isActive) {
          throw CheckoutException('Ada produk yang sudah tidak tersedia.');
        }
        if (p.stock < item.quantity) {
          throw CheckoutException('Stok "${p.name}" tersisa ${p.stock}.');
        }
        produk[p.id] = p;
      }

      // 2. Kelompokkan per toko: satu toko = satu pesanan
      final perToko = <String, List<CartItemModel>>{};
      for (final item in items) {
        perToko.putIfAbsent(produk[item.productId]!.storeId, () => []).add(item);
      }

      final now = DateTime.now();
      final checkoutId = '${user.uid}_${now.microsecondsSinceEpoch}';
      final alamatKirim = alamat.text.trim();
      final orderIds = <String>[];
      num totalSemua = 0;

      for (final entry in perToko.entries) {
        final orderItems = entry.value.map((i) {
          final p = produk[i.productId]!;
          return OrderItemModel(
            productId: p.id,
            productName: p.name, // snapshot nama
            imageUrl: p.imageUrls.isEmpty ? null : p.imageUrls.first,
            price: p.price, // snapshot harga saat checkout
            quantity: i.quantity,
          );
        }).toList();

        final subtotal =
            orderItems.fold<num>(0, (sum, i) => sum + i.price * i.quantity);
        final orderId = '${checkoutId}_${entry.key}';

        await _orderRepo.createOrder(
          OrderModel(
            checkoutId: checkoutId,
            id: orderId,
            buyerId: user.uid,
            sellerId: produk[entry.value.first.productId]!.sellerId,
            storeId: entry.key,
            items: orderItems,
            subtotal: subtotal,
            total: subtotal,
            shippingAddress: alamatKirim,
            createdAt: now,
            updatedAt: now,
          ),
        );
        orderIds.add(orderId);
        totalSemua += subtotal;
      }

      await _checkoutRepo.createCheckout(
        CheckoutModel(
          id: checkoutId,
          buyerId: user.uid,
          orderIds: orderIds,
          subtotal: totalSemua,
          total: totalSemua,
          shippingAddress: alamatKirim,
          paymentMethod: 'Simulasi',
          createdAt: now,
          updatedAt: now,
        ),
      );

      // 3. Kurangi stok setelah pesanan berhasil dibuat
      for (final item in items) {
        try {
          await _productRepo.updateStock(
            productId: item.productId,
            stock: produk[item.productId]!.stock - item.quantity,
          );
        } catch (e) {
          debugPrint('Stok gagal dikurangi: $e'); // lihat catatan Security Rules
        }
      }

      // 4. Kosongkan keranjang, lalu buka daftar pesanan
      await _sqlite.clearCart(user.uid);
      unawaited(Get.find<CartSyncService>().syncCart(user.uid));
      Get.offNamed(AppRoutes.orders);
      Get.snackbar('Pesanan berhasil', 'Pesanan simulasi sudah dibuat.');
    } on CheckoutException catch (e) {
      Get.snackbar('Checkout gagal', e.message);
    } catch (e) {
      debugPrint('Checkout error: $e');
      Get.snackbar('Checkout gagal', 'Terjadi kesalahan. Coba lagi.');
    }
    isSubmitting.value = false;
  }
}