
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/cart_sync_service.dart';
import '../../../data/models/cart_model.dart';
import '../../../data/providers/local/sqlite_provider.dart';
import '../../../data/repositories/cart_repository.dart';
import '../../controller/auth_controller.dart';

class DummyHomePage extends StatelessWidget {
  const DummyHomePage({super.key});

  Future<void> _logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Ya, Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await Get.find<AuthController>().signOut();

    if (success) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<void> _testCartSync() async {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;

    debugPrint('========== CART SYNC DEBUG ==========');
    debugPrint('USER NULL: ${user == null}');
    debugPrint('UID: ${user?.uid}');
    debugPrint('ROLES: ${user?.roles}');
    debugPrint('ACTIVE ROLE: ${user?.activeRole}');
    debugPrint('=====================================');

    if (user == null) {
      Get.snackbar(
        'Gagal',
        'Data user belum tersedia. Silakan login ulang.',
        duration: const Duration(seconds: 5),
      );
      return;
    }

    if (!user.roles.contains('buyer')) {
      Get.snackbar(
        'Role Tidak Ditemukan',
        'Role aplikasi: ${user.roles}\n'
        'Active role: ${user.activeRole}',
        duration: const Duration(seconds: 7),
      );
      return;
    }

    try {
      final sqlite = Get.find<SQLiteProvider>();
      final syncService = Get.find<CartSyncService>();
      final cartRepository = Get.find<CartRepository>();

      final productId =
          'cart-sync-test-${DateTime.now().millisecondsSinceEpoch}';

      await sqlite.addCartItem(
        buyerId: user.uid,
        item: CartItemModel(
          productId: productId,
          storeId: 'store-test-001',
          quantity: 2,
          selected: true,
        ),
      );

      final beforeSync =
          await sqlite.getUnsyncedCartItems(user.uid);

      final testItemBefore = beforeSync.any(
        (item) => item['product_id'] == productId,
      );

      await syncService.syncCart(user.uid);

      final afterSync =
          await sqlite.getUnsyncedCartItems(user.uid);

      final testItemAfter = afterSync.any(
        (item) => item['product_id'] == productId,
      );

      final remoteCart =
          await cartRepository.getCart(user.uid);

      final existsRemote = remoteCart?.items.any(
            (item) => item.productId == productId,
          ) ??
          false;

      final syncSuccess = existsRemote && !testItemAfter;

      debugPrint('========== SYNC RESULT =============');
      debugPrint('PRODUCT ID: $productId');
      debugPrint('UNSYNCED BEFORE: $testItemBefore');
      debugPrint('UNSYNCED AFTER: $testItemAfter');
      debugPrint('EXISTS IN FIRESTORE: $existsRemote');
      debugPrint('SYNC SUCCESS: $syncSuccess');
      debugPrint('=====================================');

      Get.snackbar(
        syncSuccess ? 'Sync Berhasil' : 'Sync Belum Berhasil',
        'Sebelum sync: ${testItemBefore ? "Belum tersinkron" : "Tidak ditemukan"}\n'
        'Sesudah sync: ${testItemAfter ? "Masih belum tersinkron" : "Sudah tersinkron"}\n'
        'Firestore: ${existsRemote ? "Ditemukan" : "Tidak ditemukan"}',
        duration: const Duration(seconds: 7),
      );
    } catch (e, stackTrace) {
      debugPrint('========== SYNC ERROR ==============');
      debugPrint('$e');
      debugPrint('$stackTrace');
      debugPrint('=====================================');

      Get.snackbar(
        'Error Pengujian',
        e.toString(),
        duration: const Duration(seconds: 7),
      );
    }
  }

  Future<void> _cleanupCartTestData() async {
    final user = Get.find<AuthController>().currentUser.value;

    if (user == null) {
      Get.snackbar(
        'Gagal',
        'Data user belum tersedia. Silakan login ulang.',
      );
      return;
    }

    if (!user.roles.contains('buyer')) {
      Get.snackbar(
        'Role Tidak Ditemukan',
        'Akun ini tidak memiliki role buyer.',
      );
      return;
    }

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Cleanup Data Pengujian'),
        content: const Text(
          'Hapus seluruh item dummy Cart Sync dari SQLite? '
          'Data keranjang asli tidak akan terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus Data Dummy'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final sqlite = Get.find<SQLiteProvider>();

      final deletedCount =
          await sqlite.deleteCartSyncTestItems(user.uid);

      debugPrint('========== CART CLEANUP ==========');
      debugPrint('BUYER ID: ${user.uid}');
      debugPrint('DELETED ITEMS: $deletedCount');
      debugPrint('==================================');

      Get.snackbar(
        'Cleanup Berhasil',
        '$deletedCount item dummy berhasil dihapus dari SQLite.',
        duration: const Duration(seconds: 5),
      );
    } catch (e, stackTrace) {
      debugPrint('========== CLEANUP ERROR ==========');
      debugPrint('$e');
      debugPrint('$stackTrace');
      debugPrint('===================================');

      Get.snackbar(
        'Cleanup Gagal',
        e.toString(),
        duration: const Duration(seconds: 7),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DummyScaffold(
      title: 'Home / Katalog',
      description: 'Jelajahi produk dan toko UMKM lokal Banten.',
      actions: [
        _DummyAction('Detail Produk', AppRoutes.productDetail),
        _DummyAction('Keranjang', AppRoutes.cart),
        _DummyAction('Checkout', AppRoutes.checkout),
        _DummyAction('Riwayat Pesanan', AppRoutes.orders),
        _DummyAction('Profil', AppRoutes.profile),
      ],
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: _testCartSync,
            icon: const Icon(Icons.sync),
            label: const Text('TEST CART SYNC'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _cleanupCartTestData,
            icon: const Icon(Icons.delete_outline),
            label: const Text('CLEANUP CART TEST DATA'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('LOGOUT'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class DummyProductDetailPage extends StatelessWidget {
  const DummyProductDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _DummyScaffold(
      title: 'Detail Produk',
      description:
          'Informasi produk UMKM: nama, harga, deskripsi, foto, dan stok.',
      actions: [
        _DummyAction('Kembali ke Katalog', AppRoutes.home),
        _DummyAction('Lihat Keranjang', AppRoutes.cart),
      ],
    );
  }
}

class DummyCartPage extends StatelessWidget {
  const DummyCartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _DummyScaffold(
      title: 'Keranjang',
      description:
          'Daftar produk yang dipilih pembeli sebelum checkout.',
      actions: [
        _DummyAction('Lanjut Belanja', AppRoutes.home),
        _DummyAction('Lanjut Checkout', AppRoutes.checkout),
      ],
    );
  }
}

class DummyCheckoutPage extends StatelessWidget {
  const DummyCheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _DummyScaffold(
      title: 'Checkout',
      description:
          'Halaman konfirmasi pesanan dan simulasi pembayaran.',
      actions: [
        _DummyAction('Kembali ke Keranjang', AppRoutes.cart),
        _DummyAction('Lihat Riwayat Pesanan', AppRoutes.orders),
      ],
    );
  }
}

class DummyOrdersPage extends StatelessWidget {
  const DummyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _DummyScaffold(
      title: 'Riwayat Pesanan',
      description:
          'Daftar pesanan dan informasi status pesanan pembeli.',
      actions: [
        _DummyAction('Kembali ke Home', AppRoutes.home),
        _DummyAction('Lihat Profil', AppRoutes.profile),
      ],
    );
  }
}

class DummyProfilePage extends StatelessWidget {
  const DummyProfilePage({super.key});

  Future<void> _logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Ya, Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final authController = Get.find<AuthController>();
    final success = await authController.signOut();

    if (success) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DummyScaffold(
      title: 'Profil Pengguna',
      description:
          'Informasi akun dan identitas pengguna Rupa Banten.',
      actions: [
        _DummyAction('Kembali ke Home', AppRoutes.home),
        _DummyAction('Riwayat Pesanan', AppRoutes.orders),
      ],
      footer: ElevatedButton.icon(
        onPressed: _logout,
        icon: const Icon(Icons.logout),
        label: const Text('Logout'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _DummyScaffold extends StatelessWidget {
  final String title;
  final String description;
  final List<_DummyAction> actions;
  final Widget? footer;

  const _DummyScaffold({
    required this.title,
    required this.description,
    required this.actions,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 64,
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                ...actions.map(
                  (action) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ElevatedButton(
                      onPressed: () {
                        Get.toNamed(action.route);
                      },
                      child: Text(action.label),
                    ),
                  ),
                ),
                if (footer != null) ...[
                  const SizedBox(height: 12),
                  footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DummyAction {
  final String label;
  final String route;

  const _DummyAction(this.label, this.route);
}
