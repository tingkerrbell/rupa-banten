import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/format.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.lines.isEmpty) {
          return const Center(child: Text('Keranjang kosong.'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Ini checkout simulasi. Tidak ada pembayaran sungguhan.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 16),
            const Text('Ringkasan Pesanan',
                style: TextStyle(fontWeight: FontWeight.bold)),
            for (final line in controller.lines)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(line.product?.name ?? 'Produk tidak tersedia'),
                subtitle: Text('${line.item.quantity} x ${rupiah(line.product?.price ?? 0)}'),
                trailing: Text(rupiah(line.subtotal)),
              ),
            const Divider(),
            Text(
              'Total: ${rupiah(controller.total)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.alamat,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Alamat pengiriman',
                hintText: 'Nama penerima, no. telepon, alamat lengkap',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: controller.isSubmitting.value ? null : controller.buatPesanan,
              child: Text(controller.isSubmitting.value ? 'Memproses...' : 'Buat Pesanan'),
            ),
          ],
        );
      }),
    );
  }
}