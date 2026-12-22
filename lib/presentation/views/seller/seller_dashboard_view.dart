import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../modules/profile/widgets/user_avatar.dart';
import '../notifications/widgets/notification_action_button.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../controller/auth_controller.dart';
import '../../controller/seller_dashboard_controller.dart';
import 'widgets/quick_action_button.dart';
import 'widgets/recent_order_tile.dart';
import 'widgets/summary_card.dart';

/// Membuka form toko. Bila toko berhasil disimpan, dashboard dimuat ulang.
Future<void> _openStoreForm(SellerDashboardController controller) async {
  final saved = await Get.toNamed<bool>(AppRoutes.sellerStoreForm);

  if (saved == true) {
    await controller.refreshDashboard();
  }
}

/// Membuka form tambah produk.
Future<void> _openProductForm(SellerDashboardController controller) async {
  final saved = await Get.toNamed<bool>(AppRoutes.sellerProductForm);

  if (saved == true) {
    await controller.refreshDashboard();
  }
}

/// Membuka daftar produk.
Future<void> _openProducts(SellerDashboardController controller) async {
  await Get.toNamed(AppRoutes.sellerProducts);
  await controller.refreshDashboard();
}

/// Membuka daftar pesanan.
Future<void> _openOrders(SellerDashboardController controller) async {
  await Get.toNamed(AppRoutes.sellerOrders);
  await controller.refreshDashboard();
}

/// Membuka daftar chat.
Future<void> _openChats(SellerDashboardController controller) async {
  await Get.toNamed(AppRoutes.chats);
  await controller.refreshDashboard();
}

class SellerDashboardView extends StatelessWidget {
  const SellerDashboardView({super.key});

  static SellerDashboardController _resolveController() {
    if (Get.isRegistered<SellerDashboardController>()) {
      return Get.find<SellerDashboardController>();
    }

    return Get.put(SellerDashboardController());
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
          Obx(() {
            final user = Get.find<AuthController>().currentUser.value;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Get.toNamed(AppRoutes.profile),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: UserAvatar(
                        name: user?.name ?? 'Pengguna',
                        photoUrl: user?.photoUrl,
                        radius: 20,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          const NotificationActionButton(),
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
// Loading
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
// Error dan pesan umum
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

// ---------------------------------------------------------------------------
// Belum memiliki toko
// ---------------------------------------------------------------------------

class _NoStoreState extends StatelessWidget {
  const _NoStoreState({required this.controller});

  final SellerDashboardController controller;

  @override
  Widget build(BuildContext context) {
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
// Dashboard siap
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
          Obx(() {
            final message = controller.refreshError.value;

            if (message == null) {
              return const SizedBox.shrink();
            }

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

// ---------------------------------------------------------------------------
// Header toko
// ---------------------------------------------------------------------------

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({required this.controller});

  final SellerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final store = controller.store.value;

      if (store == null) {
        return const SizedBox.shrink();
      }

      final user = Get.find<AuthController>().currentUser.value;
      final photoUrl = user?.photoUrl?.trim() ?? '';

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF48291C),
              AppColors.heritageBrown,
              Color(0xFF80502C),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppColors.heritageBrown.withValues(alpha: 0.20),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              bottom: -30,
              child: Icon(
                Icons.storefront_rounded,
                size: 125,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.turmericGold,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Text(
                        'DASHBOARD TOKO',
                        style: TextStyle(
                          color: AppColors.heritageBrown,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.verified_outlined,
                      color: AppColors.turmericGold,
                      size: 19,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _StoreProfileImage(
                      photoUrl: photoUrl,
                      name: user?.name ?? store.name,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Selamat datang di',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            store.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              height: 1.2,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (store.address.trim().isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.only(top: 13),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.turmericGold,
                          size: 17,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            store.address,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Foto profil kotak pada header toko
// ---------------------------------------------------------------------------

class _StoreProfileImage extends StatelessWidget {
  const _StoreProfileImage({required this.photoUrl, required this.name});

  final String photoUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        color: AppColors.turmericGold,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: photoUrl.isNotEmpty
          ? Image.network(
              photoUrl,
              width: 62,
              height: 62,
              fit: BoxFit.fill,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('STORE AVATAR ERROR: $error');
                return _StoreAvatarFallback(name: name);
              },
            )
          : _StoreAvatarFallback(name: name),
    );
  }
}

class _StoreAvatarFallback extends StatelessWidget {
  const _StoreAvatarFallback({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();

    return Container(
      width: 62,
      height: 62,
      alignment: Alignment.center,
      color: AppColors.warmSand,
      child: Text(
        initial,
        style: const TextStyle(
          color: AppColors.heritageBrown,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ringkasan dashboard
// ---------------------------------------------------------------------------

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

// ---------------------------------------------------------------------------
// Pesanan terbaru
// ---------------------------------------------------------------------------

class _RecentOrdersSection extends StatelessWidget {
  const _RecentOrdersSection({required this.controller});

  final SellerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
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
              child: RecentOrderTile(order: order),
            ),
        ],
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Judul section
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

// ---------------------------------------------------------------------------
// Notifikasi inline
// ---------------------------------------------------------------------------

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
