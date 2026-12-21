
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/format.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../data/models/order_model.dart';
import '../controllers/orders_controller.dart';

class OrderDetailView extends StatelessWidget {
  const OrderDetailView({super.key});

  Future<void> _requestCancellationDialog(
    BuildContext context,
    OrdersController controller,
    OrderModel order,
  ) async {
    final reason = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (_) => const _CancellationReasonDialog(),
    );

    if (!context.mounted || reason == null || reason.trim().isEmpty) {
      return;
    }

    await controller.requestCancellation(order, reason.trim());
  }

  Future<void> _confirmReceivedDialog(
    BuildContext context,
    OrdersController controller,
    OrderModel order,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Pesanan'),
        content: const Text(
          'Apakah kamu yakin barang sudah diterima dengan baik? '
          'Setelah dikonfirmasi, pesanan akan ditandai selesai.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Belum'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Ya, Sudah Diterima'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmed != true) return;

    await controller.confirmReceived(order);
  }

  String _cancellationLabel(String status) {
    switch (status) {
      case 'requested':
        return 'Menunggu persetujuan seller';
      case 'approved':
        return 'Pembatalan disetujui';
      case 'rejected':
        return 'Pembatalan ditolak seller';
      default:
        return 'Belum ada pengajuan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final initialOrder = Get.arguments as OrderModel;
    final controller = Get.find<OrdersController>();

    return Obx(() {
      final order = controller.findOrder(initialOrder.id) ?? initialOrder;

      final canRequestCancellation =
          ['pending', 'processing'].contains(order.status) &&
          order.cancellationStatus == 'none';

      final canConfirmReceived = order.status == 'shipped';

      final isBusy = controller.busyOrderId.value == order.id;

      return Scaffold(
        appBar: AppBar(title: const Text('Detail Pesanan')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Status: ${statusLabel(order.status)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Tanggal: ${tanggal(order.createdAt)}'),
            const SizedBox(height: 8),
            Text('Alamat: ${order.shippingAddress}'),

            if (order.status == 'completed') ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pesanan telah selesai. Terima kasih sudah berbelanja!',
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (order.cancellationStatus != 'none') ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Pengajuan Pembatalan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(_cancellationLabel(order.cancellationStatus)),
                    if (order.cancellationReason != null) ...[
                      const SizedBox(height: 6),
                      Text('Alasan: ${order.cancellationReason}'),
                    ],
                  ],
                ),
              ),
            ],

            const Divider(height: 32),

            for (final item in order.items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: AppNetworkImage(
                  url: item.imageUrl,
                  width: 56,
                  height: 56,
                ),
                title: Text(item.productName),
                subtitle: Text('${item.quantity} x ${rupiah(item.price)}'),
                trailing: Text(rupiah(item.price * item.quantity)),
              ),

            const Divider(height: 32),
            Text(
              'Total: ${rupiah(order.total)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        bottomNavigationBar: canConfirmReceived || canRequestCancellation
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (canConfirmReceived)
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: isBusy
                                ? null
                                : () => _confirmReceivedDialog(
                                    context,
                                    controller,
                                    order,
                                  ),
                            icon: isBusy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.check_circle_outline),
                            label: Text(
                              isBusy
                                  ? 'Memproses...'
                                  : 'Pesanan Sudah Diterima',
                            ),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),

                      if (canConfirmReceived && canRequestCancellation)
                        const SizedBox(height: 10),

                      if (canRequestCancellation)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: isBusy
                                ? null
                                : () => _requestCancellationDialog(
                                    context,
                                    controller,
                                    order,
                                  ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: isBusy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Ajukan Pembatalan'),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            : null,
      );
    });
  }
}

class _CancellationReasonDialog extends StatefulWidget {
  const _CancellationReasonDialog();

  @override
  State<_CancellationReasonDialog> createState() =>
      _CancellationReasonDialogState();
}

class _CancellationReasonDialogState extends State<_CancellationReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.of(context).pop(_reasonController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ajukan Pembatalan'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tuliskan alasan mengapa kamu ingin membatalkan pesanan ini. '
              'Pengajuan akan diperiksa oleh seller.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reasonController,
              autofocus: true,
              maxLength: 500,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Alasan pembatalan',
                hintText: 'Contoh: Salah memilih produk',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Alasan pembatalan wajib diisi';
                }

                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kembali'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Kirim Pengajuan'),
        ),
      ],
    );
  }
}
