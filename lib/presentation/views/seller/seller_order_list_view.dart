import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../data/models/order_model.dart';
import '../../controller/seller_order_list_controller.dart';
import 'utils/seller_order_status.dart';
import 'widgets/order_status_badge.dart';
import 'widgets/recent_order_tile.dart';

class SellerOrderListView extends GetView<SellerOrderListController> {
  const SellerOrderListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivoryCream,
      appBar: AppBar(title: const Text('Pesanan Masuk')),
      body: SafeArea(
        child: Obx(() {
          switch (controller.status.value) {
            case SellerOrderListStatus.loading:
              return const _LoadingState();

            case SellerOrderListStatus.error:
              return _ErrorState(
                message: controller.errorMessage.value,
                onRetry: controller.retry,
              );

            case SellerOrderListStatus.ready:
              {
                final orderId = controller.takePendingOrderId();

                if (orderId != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!context.mounted) return;

                    final exists = controller.orders.any(
                      (order) => order.id == orderId,
                    );

                    if (exists) {
                      _openDetail(context, controller, orderId);
                    } else {
                      Get.snackbar(
                        'Pesanan tidak ditemukan',
                        'Pesanan tidak tersedia di daftar seller.',
                      );
                    }
                  });
                }

                return _ReadyState(controller: controller);
              }
          }
        }),
      ),
    );
  }
}

String _shortId(String id) {
  return id.length <= 8 ? id : id.substring(0, 8);
}

String _formatDateTime(DateTime? value) {
  if (value == null) return 'Tanggal tidak tersedia';

  final local = value.toLocal();

  String two(int n) => n.toString().padLeft(2, '0');

  return '${two(local.day)}/${two(local.month)}/${local.year}, '
      '${two(local.hour)}:${two(local.minute)}';
}

Future<void> _openDetail(
  BuildContext context,
  SellerOrderListController controller,
  String orderId,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.ivoryCream,
    constraints: const BoxConstraints(maxWidth: 640),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _OrderDetailSheet(orderId: orderId, controller: controller),
  );
}

Future<void> _changeStatus(
  BuildContext context,
  SellerOrderListController controller,
  OrderModel order,
  SellerOrderStatus target,
) async {
  final messenger = ScaffoldMessenger.of(context);
  var restoreStock = true;

  if (target.isDestructiveAction) {
    final choice = await showDialog<bool>(
      context: context,
      builder: (_) => _CancelOrderDialog(order: order),
    );

    if (choice == null) return;

    restoreStock = choice;
  } else {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${target.actionLabel}?'),
        content: Text(
          'Status pesanan #${_shortId(order.id)} akan diubah menjadi '
          '"${target.label}".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(target.actionLabel),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
  }

  final result = await controller.changeStatus(
    order,
    target,
    restoreStock: restoreStock,
  );

  if (!context.mounted) return;

  final warning = result.warning;

  final message = result.isSuccess
      ? (warning ?? 'Status pesanan diubah menjadi "${target.label}".')
      : (result.message ?? 'Gagal memperbarui status pesanan.');

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: warning != null ? 8 : 4),
      ),
    );
}

// Loading dan error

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
            'Memuat pesanan...',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontSize: 14, color: AppColors.mutedBrown),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.mutedBrown,
            ),
            const SizedBox(height: 16),
            Text(
              'Pesanan gagal dimuat',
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
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(minimumSize: const Size(160, 48)),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

// Halaman daftar pesanan

class _ReadyState extends StatelessWidget {
  const _ReadyState({required this.controller});

  final SellerOrderListController controller;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Obx(
              () => controller.busyOrderId.value == null
                  ? const SizedBox(height: 4)
                  : const LinearProgressIndicator(
                      minHeight: 4,
                      color: AppColors.heritageBrown,
                    ),
            ),
            Obx(() {
              final message = controller.refreshError.value;

              if (message == null) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _InlineNotice(
                  message: message,
                  onAction: controller.refreshOrders,
                ),
              );
            }),
            _FilterBar(controller: controller),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.heritageBrown,
                onRefresh: controller.refreshOrders,
                child: _OrderList(controller: controller),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final SellerOrderListController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final selected = controller.statusFilter.value;

      Widget chip(
        String label,
        int count,
        bool isSelected,
        VoidCallback onTap,
      ) {
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text('$label ($count)'),
            selected: isSelected,
            onSelected: (_) => onTap(),
            showCheckmark: true,
            checkmarkColor: AppColors.softWhite,
            backgroundColor: AppColors.softWhite,
            selectedColor: AppColors.heritageBrown,
            side: const BorderSide(color: AppColors.borderSand),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            labelStyle: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: isSelected ? AppColors.softWhite : AppColors.charcoal,
            ),
          ),
        );
      }

      return SizedBox(
        height: 56,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          children: [
            chip(
              'Semua',
              controller.countFor(null),
              selected == null,
              () => controller.setFilter(null),
            ),
            for (final item in SellerOrderStatus.filterOptions)
              chip(
                item.label,
                controller.countFor(item),
                selected == item,
                () => controller.setFilter(item),
              ),
          ],
        ),
      );
    });
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.controller});

  final SellerOrderListController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.filteredOrders;
      final busy = controller.busyOrderId.value != null;

      if (items.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            _EmptyOrders(
              hasAnyOrder: controller.orders.isNotEmpty,
              filter: controller.statusFilter.value,
              onShowAll: () => controller.setFilter(null),
            ),
          ],
        );
      }

      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = items[index];

          return RecentOrderTile(
            key: ValueKey(order.id),
            order: order,
            onTap: busy
                ? null
                : () => _openDetail(context, controller, order.id),
          );
        },
      );
    });
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders({
    required this.hasAnyOrder,
    required this.filter,
    required this.onShowAll,
  });

  final bool hasAnyOrder;
  final SellerOrderStatus? filter;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = hasAnyOrder && filter != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 56,
            color: AppColors.mutedBrown,
          ),
          const SizedBox(height: 16),
          Text(
            filtered
                ? 'Tidak ada pesanan "${filter!.label}"'
                : 'Belum ada pesanan masuk',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            filtered
                ? 'Coba pilih status lain atau tampilkan semua pesanan.'
                : 'Pesanan dari pembeli akan muncul di sini.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: AppColors.mutedBrown,
            ),
          ),
          if (filtered) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: onShowAll,
              child: const Text('Tampilkan Semua'),
            ),
          ],
        ],
      ),
    );
  }
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({required this.message, required this.onAction});

  final String message;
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
          TextButton(onPressed: onAction, child: const Text('Coba Lagi')),
        ],
      ),
    );
  }
}

// Detail pesanan seller

class _OrderDetailSheet extends StatelessWidget {
  const _OrderDetailSheet({required this.orderId, required this.controller});

  final String orderId;
  final SellerOrderListController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final order = controller.orders.firstWhereOrNull(
        (item) => item.id == orderId,
      );

      if (order == null) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Pesanan tidak ditemukan.', style: textTheme.bodyMedium),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      }

      final orderStatus = SellerOrderStatus.fromCode(order.status);
      final actions = controller.nextActionsFor(order);
      final busy = controller.busyOrderId.value != null;
      final busyHere = controller.busyOrderId.value == orderId;

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pesanan #${_shortId(order.id)}',
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
                if (busyHere)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.heritageBrown,
                      ),
                    ),
                  ),
                Flexible(child: OrderStatusBadge.fromStatus(orderStatus)),
              ],
            ),
            const SizedBox(height: 16),
            _InfoRow(label: 'ID Pesanan', value: order.id, selectable: true),
            _InfoRow(label: 'Tanggal', value: _formatDateTime(order.createdAt)),

            const SizedBox(height: 8),
            const Divider(color: AppColors.borderSand),
            const SizedBox(height: 8),

            Text(
              'Informasi Penerima',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 10),

            _InfoRow(
              label: 'Nama Penerima',
              value: order.receiverName?.trim().isNotEmpty == true
                  ? order.receiverName!.trim()
                  : 'Tidak tersedia',
            ),

            _InfoRow(
              label: 'Nomor Telepon',
              value: order.receiverPhone?.trim().isNotEmpty == true
                  ? order.receiverPhone!.trim()
                  : 'Tidak tersedia',
              selectable: true,
            ),

            _InfoRow(
              label: 'Alamat Pengiriman',
              value: order.shippingAddress.trim().isEmpty
                  ? 'Tidak tersedia'
                  : order.shippingAddress,
            ),

            if (order.cancellationStatus == 'requested') ...[
              const SizedBox(height: 12),
              _CancellationRequestPanel(order: order, controller: controller),
            ],

            if (order.cancellationStatus == 'approved') ...[
              const SizedBox(height: 12),
              const _CancellationStatusNotice(
                message: 'Permintaan pembatalan telah disetujui.',
                icon: Icons.check_circle_outline,
              ),
            ],

            if (order.cancellationStatus == 'rejected') ...[
              const SizedBox(height: 12),
              const _CancellationStatusNotice(
                message:
                    'Permintaan pembatalan telah ditolak. '
                    'Pesanan tetap berjalan.',
                icon: Icons.info_outline,
              ),
            ],

            const SizedBox(height: 8),
            const Divider(color: AppColors.borderSand),
            const SizedBox(height: 8),
            Text(
              'Produk Dipesan',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 8),

            for (final item in order.items) _ItemRow(item: item),

            const Divider(color: AppColors.borderSand),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Total',
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                  Text(
                    rupiah(order.total),
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.heritageBrown,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            if (actions.isEmpty)
              _FinalNote(status: orderStatus)
            else
              for (final target in actions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: target.isDestructiveAction
                      ? OutlinedButton(
                          onPressed: busy
                              ? null
                              : () => _changeStatus(
                                  context,
                                  controller,
                                  order,
                                  target,
                                ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(target.actionLabel),
                        )
                      : ElevatedButton(
                          onPressed: busy
                              ? null
                              : () => _changeStatus(
                                  context,
                                  controller,
                                  order,
                                  target,
                                ),
                          child: Text(target.actionLabel),
                        ),
                ),
          ],
        ),
      );
    });
  }
}

// Panel permintaan pembatalan buyer

class _CancellationRequestPanel extends StatelessWidget {
  const _CancellationRequestPanel({
    required this.order,
    required this.controller,
  });

  final OrderModel order;
  final SellerOrderListController controller;

  Future<void> _respond(BuildContext context, {required bool approved}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(approved ? 'Setujui pembatalan?' : 'Tolak pembatalan?'),
        content: Text(
          approved
              ? 'Pesanan akan dibatalkan. Stok produk akan dikembalikan.'
              : 'Permintaan pembatalan buyer akan ditolak. '
                    'Pesanan tetap berjalan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Kembali'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: approved
                  ? AppColors.heritageBrown
                  : AppColors.error,
            ),
            child: Text(approved ? 'Setujui' : 'Tolak'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    final result = await controller.respondToCancellation(
      order,
      approved: approved,
    );

    if (!context.mounted) return;

    final message = result.isSuccess
        ? (result.warning ??
              (approved
                  ? 'Permintaan pembatalan disetujui.'
                  : 'Permintaan pembatalan ditolak.'))
        : (result.message ?? 'Gagal memproses permintaan.');

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: Duration(seconds: result.warning != null ? 8 : 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final reason = order.cancellationReason?.trim();
    final canRespond = controller.canRespondToCancellation(order);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ivoryCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.heritageBrown,
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Permintaan Pembatalan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Alasan dari pembeli',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedBrown,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            reason == null || reason.isEmpty
                ? 'Tidak ada alasan yang diberikan.'
                : reason,
            style: const TextStyle(fontSize: 14, color: AppColors.charcoal),
          ),
          const SizedBox(height: 10),
          _InfoRow(
            label: 'Waktu pengajuan',
            value: _formatDateTime(order.cancellationRequestedAt),
          ),

          if (!canRespond) ...[
            const SizedBox(height: 10),
            const _CancellationStatusNotice(
              message:
                  'Status pesanan sudah berubah. '
                  'Pengajuan ini tidak dapat diproses.',
              icon: Icons.warning_amber_rounded,
            ),
          ] else ...[
            const SizedBox(height: 14),
            Obx(() {
              final busy = controller.busyOrderId.value != null;

              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy
                          ? null
                          : () => _respond(context, approved: false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        minimumSize: const Size.fromHeight(44),
                      ),
                      child: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: busy
                          ? null
                          : () => _respond(context, approved: true),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                      child: const Text('Setujui'),
                    ),
                  ),
                ],
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _CancellationStatusNotice extends StatelessWidget {
  const _CancellationStatusNotice({required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.ivoryCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.heritageBrown, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
            ),
          ),
        ],
      ),
    );
  }
}

// Informasi pesanan

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.selectable = false,
  });

  final String label;
  final String value;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final valueStyle = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontSize: 14, color: AppColors.charcoal);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontSize: 12, color: AppColors.mutedBrown),
          ),
          const SizedBox(height: 2),
          selectable
              ? SelectableText(value, style: valueStyle)
              : Text(value, style: valueStyle),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final OrderItemModel item;

  static const double _imageSize = 48;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: _imageSize,
              height: _imageSize,
              color: AppColors.ivoryCream,
              child: AppNetworkImage(
                url: item.imageUrl,
                width: _imageSize,
                height: _imageSize,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.quantity} × ${rupiah(item.price)}',
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            rupiah(item.price * item.quantity),
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}

class _FinalNote extends StatelessWidget {
  const _FinalNote({required this.status});

  final SellerOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final message = switch (status) {
      SellerOrderStatus.completed =>
        'Pesanan selesai. Status tidak dapat diubah lagi.',
      SellerOrderStatus.cancelled =>
        'Pesanan dibatalkan. Status tidak dapat diubah lagi.',
      _ => 'Status tidak dikenal. Tidak ada aksi yang tersedia.',
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.ivoryCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_outline, size: 18, color: AppColors.mutedBrown),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontSize: 12, color: AppColors.charcoal),
            ),
          ),
        ],
      ),
    );
  }
}

// Dialog pembatalan langsung oleh seller

class _CancelOrderDialog extends StatefulWidget {
  const _CancelOrderDialog({required this.order});

  final OrderModel order;

  @override
  State<_CancelOrderDialog> createState() => _CancelOrderDialogState();
}

class _CancelOrderDialogState extends State<_CancelOrderDialog> {
  bool _restoreStock = true;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Batalkan pesanan ini?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pesanan #${_shortId(widget.order.id)} akan dibatalkan '
            'dan tidak dapat diaktifkan kembali.',
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _restoreStock,
            onChanged: (value) {
              setState(() {
                _restoreStock = value ?? true;
              });
            },
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Kembalikan stok produk'),
            subtitle: const Text(
              'Matikan bila stok pesanan ini sebelumnya tidak terpotong, '
              'misalnya pesanan lama.',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kembali'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_restoreStock),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Batalkan Pesanan'),
        ),
      ],
    );
  }
}
