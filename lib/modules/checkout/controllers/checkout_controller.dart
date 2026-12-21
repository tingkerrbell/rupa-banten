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
import '../../cart/controllers/cart_controller.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/notification_repository.dart';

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
  final _notificationRepo = Get.find<NotificationRepository>();

  final alamat = TextEditingController();
  final lines = <CartLine>[].obs;
  final isLoading = true.obs;
  final isSubmitting = false.obs;

  final Set<String> _selectedProductIds = {};
  bool _hasSelectionArgument = false;

  String get receiverName => _auth.currentUser.value?.name ?? '';
  String get receiverPhone => _auth.currentUser.value?.phone ?? '';

  num get total => lines.fold<num>(0, (sum, line) => sum + line.subtotal);

  List<CartItemModel> _filterItems(List<CartItemModel> items) {
    if (!_hasSelectionArgument) return items;

    return items
        .where((item) => _selectedProductIds.contains(item.productId))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();

    final arguments = Get.arguments;

    if (arguments is List) {
      _hasSelectionArgument = true;
      _selectedProductIds.addAll(arguments.whereType<String>());
    }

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
      final user = _auth.currentUser.value;

      if (user == null) {
        lines.clear();
        return;
      }

      final allItems = await _sqlite.getCartItems(user.uid);
      final items = _filterItems(allItems);
      final result = <CartLine>[];

      for (final item in items) {
        result.add(
          CartLine(item, await _productRepo.getProductById(item.productId)),
        );
      }

      lines.assignAll(result);
    } catch (e) {
      debugPrint('LOAD CHECKOUT ERROR: $e');
      Get.snackbar('Gagal', 'Ringkasan pesanan tidak dapat dimuat.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> buatPesanan() async {
    final user = _auth.currentUser.value;
    if (user == null) return;

    final namaPenerima = user.name.trim();
    final teleponPenerima = user.phone?.trim() ?? '';
    final alamatTujuan = alamat.text.trim();

    if (namaPenerima.isEmpty) {
      Get.snackbar(
        'Nama belum tersedia',
        'Lengkapi nama melalui halaman profil.',
      );
      return;
    }

    if (teleponPenerima.isEmpty) {
      Get.snackbar(
        'Nomor telepon belum tersedia',
        'Tambahkan nomor telepon melalui halaman profil.',
      );
      return;
    }

    if (alamatTujuan.isEmpty) {
      Get.snackbar('Alamat kosong', 'Isi alamat tujuan pengiriman dulu.');
      return;
    }

    if (!await _connectivity.isConnected) {
      Get.snackbar('Offline', 'Checkout membutuhkan koneksi internet.');
      return;
    }

    isSubmitting.value = true;

    try {
      final allItems = await _sqlite.getCartItems(user.uid);
      final items = _filterItems(allItems);

      if (items.isEmpty) {
        throw CheckoutException(
          'Tidak ada barang yang dipilih untuk checkout.',
        );
      }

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

      final perToko = <String, List<CartItemModel>>{};

      for (final item in items) {
        perToko
            .putIfAbsent(produk[item.productId]!.storeId, () => [])
            .add(item);
      }

      final now = DateTime.now();
      final checkoutId = '${user.uid}_${now.microsecondsSinceEpoch}';

      final orderIds = <String>[];
      num totalSemua = 0;

      for (final entry in perToko.entries) {
        final orderItems = entry.value.map((item) {
          final p = produk[item.productId]!;

          return OrderItemModel(
            productId: p.id,
            productName: p.name,
            imageUrl: p.imageUrls.isEmpty ? null : p.imageUrls.first,
            price: p.price,
            quantity: item.quantity,
          );
        }).toList();

        final subtotal = orderItems.fold<num>(
          0,
          (sum, item) => sum + item.price * item.quantity,
        );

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
            receiverName: namaPenerima,
            receiverPhone: teleponPenerima,
            shippingAddress: alamatTujuan,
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
          receiverName: namaPenerima,
          receiverPhone: teleponPenerima,
          shippingAddress: alamatTujuan,
          paymentMethod: 'Simulasi',
          createdAt: now,
          updatedAt: now,
        ),
      );

      for (final item in items) {
        try {
          await _productRepo.updateStock(
            productId: item.productId,
            stock: produk[item.productId]!.stock - item.quantity,
          );
        } catch (e) {
          debugPrint('Stok gagal dikurangi: $e');
        }
      }

      for (final item in items) {
        await _sqlite.removeCartItem(
          buyerId: user.uid,
          productId: item.productId,
        );
      }

      for (final entry in perToko.entries) {
        final sellerId = produk[entry.value.first.productId]!.sellerId;
        final orderId = '${checkoutId}_${entry.key}';

        try {
          await _notificationRepo.createNotification(
            uid: sellerId,
            notification: NotificationModel(
              id: 'new_order_$orderId',
              title: 'Pesanan Baru',
              body: 'Kamu menerima pesanan baru. ID pesanan: $orderId',
              type: 'new_order',
              targetRole: 'seller',
              referenceId: orderId,
              isRead: false,
              createdAt: now,
            ),
          );
        } catch (e) {
          debugPrint('NOTIFICATION ERROR ($sellerId): $e');
        }
      }

      unawaited(Get.find<CartSyncService>().syncCart(user.uid));

      Get.offNamed(AppRoutes.orders);
      Get.snackbar('Pesanan berhasil', 'Pesanan simulasi sudah dibuat.');
    } on CheckoutException catch (e) {
      Get.snackbar('Checkout gagal', e.message);
    } catch (e, st) {
      debugPrint('CHECKOUT ERROR: $e\n$st');
      Get.snackbar('Checkout gagal', 'Terjadi kesalahan. Coba lagi.');
    } finally {
      isSubmitting.value = false;
    }
  }
}
