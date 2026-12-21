
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivoryCream,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppColors.ivoryCream,
        foregroundColor: AppColors.heritageBrown,
        elevation: 0,
      ),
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
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: AppColors.mutedBrown,
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Ringkasan Pesanan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.heritageBrown,
              ),
            ),
            const SizedBox(height: 8),

            for (final line in controller.lines)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(line.product?.name ?? 'Produk tidak tersedia'),
                subtitle: Text(
                  '${line.item.quantity} x ${rupiah(line.product?.price ?? 0)}',
                ),
                trailing: Text(rupiah(line.subtotal)),
              ),

            const Divider(),
            Text(
              'Total: ${rupiah(controller.total)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.heritageBrown,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Informasi Penerima',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.heritageBrown,
              ),
            ),
            const SizedBox(height: 12),

            _ReceiverField(
              icon: Icons.person_outline,
              label: 'Nama penerima',
              value: controller.receiverName,
            ),
            const SizedBox(height: 10),
            _ReceiverField(
              icon: Icons.phone_outlined,
              label: 'Nomor telepon',
              value: controller.receiverPhone.isEmpty
                  ? 'Belum ditambahkan di profil'
                  : controller.receiverPhone,
            ),

            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Get.toNamed('/profile'),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Ubah melalui profil'),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Alamat Tujuan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.heritageBrown,
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: controller.alamat,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText:
                    'Masukkan alamat lengkap, nama jalan, nomor rumah, '
                    'RT/RW, kelurahan, kecamatan, dan patokan.',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
                filled: true,
                fillColor: AppColors.fieldFill,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.isSubmitting.value
                    ? null
                    : controller.buatPesanan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.heritageBrown,
                  foregroundColor: AppColors.softWhite,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: controller.isSubmitting.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.softWhite,
                        ),
                      )
                    : const Text('Buat Pesanan'),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _ReceiverField extends StatelessWidget {
  const _ReceiverField({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.terracotta),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedBrown,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Belum tersedia' : value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
