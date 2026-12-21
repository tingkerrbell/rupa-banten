import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../notifications/widgets/notification_action_button.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../controller/auth_controller.dart';
import '../../controller/seller_dashboard_controller.dart';
import 'widgets/quick_action_button.dart';
import 'widgets/recent_order_tile.dart';
import 'widgets/summary_card.dart';

/// Membuka form toko. Bila toko berhasil disimpan (hasil true), dashboard
/// dimuat ulang agar data terbaru tampil.
Future<void> _openStoreForm(SellerDashboardController controller) async {
  final saved = await Get.toNamed<bool>(AppRoutes.sellerStoreForm);

  if (saved == true) {
    await controller.refreshDashboard();
  }
}

/// Membuka form tambah produk. Dashboard dimuat ulang bila produk tersimpan.
Future<void> _openProductForm(SellerDashboardController controller) async {
  final saved = await Get.toNamed<bool>(AppRoutes.sellerProductForm);

  if (saved == true) {
    await controller.refreshDashboard();
  }
}

/// Membuka daftar produk. Dashboard selalu dimuat ulang saat kembali,
/// karena jumlah produk bisa berubah (tambah/hapus) di sana.
Future<void> _openProducts(SellerDashboardController controller) async {
  await Get.toNamed(AppRoutes.sellerProducts);
  await controller.refreshDashboard();
}

/// Membuka daftar pesanan. Dashboard dimuat ulang saat kembali, karena
/// jumlah pesanan menunggu konfirmasi bisa berubah di sana.
Future<void> _openOrders(SellerDashboardController controller) async {
  await Get.toNamed(AppRoutes.sellerOrders);
  await controller.refreshDashboard();
}

Future<void> _openChats(SellerDashboardController controller) async {
  await Get.toNamed(AppRoutes.chats);
  await controller.refreshDashboard();
}

class SellerDashboardView extends StatelessWidget {
  const SellerDashboardView({super.key});

  /// Mengambil controller dari GetX.
  static SellerDashboardController _resolveController() {
    if (Get.isRegistered<SellerDashboardController>()) {
      return Get.find<SellerDashboardController>();
    }
    return Get.put(SellerDashboardController());
  }

  Future<void> _logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar dari akun seller?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Ya, Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await Get.find<AuthController>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _resolveController();

    return Scaffold(
      backgroundColor: AppColors.ivoryCream,
      appBar: AppBar(
        title: const Text('Dashboard Penjual'),
        automaticallyImplyLeading: false,
        actions: [
          const NotificationActionButton(),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          switch (controller.status.value) {
            case SellerDashboardStatus.loading:
              return const _LoadingState();
            case SellerDashboardStatus.error:
              return _MessageState(
                icon: Icons.error_outline,
                title: 'Dashboard gagal dimuat',
                message: controller.errorMessage.value,
                actionLabel: 'Coba Lagi',
                onAction: controller.retry,
              );
            case SellerDashboardStatus.noStore:
              return _NoStoreState(controller: controller);
            case SellerDashboardStatus.ready:
              return _ReadyState(controller: controller);
          }
        }),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// State: loading
// ---------------------------------------------------------------------------

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.heritageBrown),
          const SizedBox(height: 16),
          Text(
            'Memuat dashboard…',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontSize: 14, color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// State: error dan pesan umum
// ---------------------------------------------------------------------------

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.mutedBrown),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.mutedBrown,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.heritageBrown,
                  foregroundColor: AppColors.softWhite,
                  minimumSize: const Size(160, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// State: belum punya toko

class _NoStoreState extends StatelessWidget {
  const _NoStoreState({required this.controller});

  final SellerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    // ListView agar pull-to-refresh tetap bisa dipakai (mis. setelah toko
    // dibuat dari perangkat lain).
    return RefreshIndicator(
      color: AppColors.heritageBrown,
      onRefresh: controller.refreshDashboard,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 32),
        children: [
          Icon(
            Icons.storefront_outlined,
            size: 56,
            color: AppColors.mutedBrown,
          ),
          const SizedBox(height: 16),
          Text(
            'Anda belum memiliki toko',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Buat profil toko untuk mulai menambahkan produk dan menerima '
            'pesanan.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontSize: 14, color: AppColors.mutedBrown),
          ),
          const SizedBox(height: 24),

          QuickActionButton(
            icon: Icons.add_business_outlined,
            title: 'Buat Toko',
            subtitle: 'Isi nama dan alamat toko Anda',
            onTap: () => _openStoreForm(controller),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// State: ready
// ---------------------------------------------------------------------------

class _ReadyState extends StatelessWidget {
  const _ReadyState({required this.controller});

  final SellerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.heritageBrown,
      onRefresh: controller.refreshDashboard,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _StoreHeader(controller: controller),
          // Pesan jika refresh gagal tetapi data lama masih ditampilkan.
          Obx(() {
            final message = controller.refreshError.value;
            if (message == null) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _InlineNotice(
                message: message,
                actionLabel: 'Coba Lagi',
                onAction: controller.refreshDashboard,
              ),
            );
          }),
          const SizedBox(height: 16),
          _SummaryRow(controller: controller),
          const SizedBox(height: 24),
          const _SectionTitle('Aksi Cepat'),
          const SizedBox(height: 12),
          // Lihat Pesanan: halamannya belum ada, onTap tidak diisi -> nonaktif.
          QuickActionButton(
            icon: Icons.add_box_outlined,
            title: 'Tambah Produk',
            subtitle: 'Tambahkan produk baru ke toko',
            onTap: () => _openProductForm(controller),
          ),
          const SizedBox(height: 8),
          QuickActionButton(
            icon: Icons.inventory_2_outlined,
            title: 'Kelola Produk',
            subtitle: 'Lihat, ubah, dan hapus produk',
            onTap: () => _openProducts(controller),
          ),
          const SizedBox(height: 8),
          QuickActionButton(
            icon: Icons.storefront_outlined,
            title: 'Kelola Toko',
            subtitle: 'Ubah informasi toko',
            onTap: () => _openStoreForm(controller),
          ),
          const SizedBox(height: 8),
          QuickActionButton(
            icon: Icons.receipt_long_outlined,
            title: 'Lihat Pesanan',
            subtitle: 'Proses pesanan yang masuk',
            onTap: () => _openOrders(controller),
          ),
          const SizedBox(height: 8),
          QuickActionButton(
            icon: Icons.chat_bubble_outline,
            title: 'Pesan Pembeli',
            subtitle: 'Balas pesan dari pembeli',
            onTap: () => _openChats(controller),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Pesanan Terbaru'),
          const SizedBox(height: 12),
          _RecentOrdersSection(controller: controller),
        ],
      ),
    );
  }
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({required this.controller});

  final SellerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final store = controller.store.value;
      if (store == null) return const SizedBox.shrink();

      final name = store.name.trim();
      final initial = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Inisial toko pada lingkaran Warm Sand (fallback logo, Design
          // System §14.8). Gambar toko belum ditangani di tahap dashboard.
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.warmSand,
              shape: BoxShape.circle,
            ),
            child: Text(
              initial,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.heritageBrown,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
                if (store.address.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    store.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.controller});

  final SellerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Obx(() {
              final failed = controller.productsLoadFailed.value;

              return SummaryCard(
                icon: Icons.inventory_2_outlined,
                label: 'Produk',
                value: controller.productCount.value,
                hasError: failed,
                onTap: failed ? controller.retry : null,
              );
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Obx(() {
              final failed = controller.ordersLoadFailed.value;

              return SummaryCard(
                icon: Icons.receipt_long_outlined,
                label: 'Menunggu Konfirmasi',
                value: controller.pendingOrderCount.value,
                caption: failed
                    ? null
                    : 'dari ${controller.totalOrderCount.value} pesanan',
                hasError: failed,
                onTap: failed ? controller.retry : null,
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _RecentOrdersSection extends StatelessWidget {
  const _RecentOrdersSection({required this.controller});

  final SellerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Jangan menampilkan "belum ada pesanan" bila pesanan sebenarnya gagal
      // dimuat.
      if (controller.ordersLoadFailed.value) {
        return _InlineNotice(
          message: 'Pesanan gagal dimuat.',
          actionLabel: 'Coba Lagi',
          onAction: controller.retry,
        );
      }

      final orders = controller.recentOrders.toList();

      if (orders.isEmpty) {
        return Text(
          'Belum ada pesanan masuk.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontSize: 14, color: AppColors.mutedBrown),
        );
      }

      return Column(
        children: [
          for (final order in orders)
            Padding(
              key: ValueKey(order.id),
              padding: const EdgeInsets.only(bottom: 12),
              // Tanpa onTap: halaman detail pesanan belum ada.
              child: RecentOrderTile(order: order),
            ),
        ],
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Komponen kecil
// ---------------------------------------------------------------------------

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.charcoal,
      ),
    );
  }
}

/// Pesan error kecil di dalam halaman. Ditandai ikon dan teks, tidak hanya
/// warna.
class _InlineNotice extends StatelessWidget {
  const _InlineNotice({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 20, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.charcoal,
              ),
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.heritageBrown,
              minimumSize: const Size(48, 48),
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
