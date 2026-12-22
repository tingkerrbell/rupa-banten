import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_page_header.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivoryCream,
      appBar: const AppPageHeader(
        title: 'Checkout',
        icon: Icons.shopping_bag_outlined,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.heritageBrown),
          );
        }

        if (controller.lines.isEmpty) {
          return const Center(
            child: Text(
              'Keranjang kosong.',
              style: TextStyle(
                color: AppColors.mutedBrown,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
          children: [
            // INFORMASI CHECKOUT
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1D3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE7C77D)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.heritageBrown,
                    size: 21,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Checkout ini merupakan simulasi transaksi. '
                      'Tidak ada pembayaran sungguhan.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: AppColors.heritageBrown,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            _SectionHeading(
              title: 'Ringkasan Pesanan',
              icon: Icons.receipt_long_rounded,
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSand),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < controller.lines.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 22, color: AppColors.borderSand),
                    _OrderLine(
                      name:
                          controller.lines[i].product?.name ??
                          'Produk tidak tersedia',
                      quantity: controller.lines[i].item.quantity,
                      price: controller.lines[i].product?.price ?? 0,
                      subtotal: controller.lines[i].subtotal,
                    ),
                  ],
                  const Divider(height: 26, color: AppColors.borderSand),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Pembayaran',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                      Text(
                        rupiah(controller.total),
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.heritageBrown,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _SectionHeading(
              title: 'Informasi Penerima',
              icon: Icons.person_pin_circle_rounded,
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSand),
              ),
              child: Column(
                children: [
                  _ReceiverField(
                    icon: Icons.person_outline_rounded,
                    label: 'Nama penerima',
                    value: controller.receiverName,
                  ),
                  const Divider(height: 22, color: AppColors.borderSand),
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
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Ubah melalui profil'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.heritageBrown,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _SectionHeading(
              title: 'Alamat Tujuan',
              icon: Icons.location_on_rounded,
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSand),
              ),
              child: TextField(
                controller: controller.alamat,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText:
                      'Masukkan alamat lengkap, nama jalan, nomor rumah, '
                      'RT/RW, kelurahan, kecamatan, dan patokan.',
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedBrown,
                    height: 1.5,
                  ),
                  alignLabelWithHint: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  filled: true,
                  fillColor: Colors.transparent,
                ),
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: controller.isSubmitting.value
                    ? null
                    : controller.buatPesanan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.heritageBrown,
                  foregroundColor: AppColors.softWhite,
                  disabledBackgroundColor: AppColors.mutedBrown,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: controller.isSubmitting.value
                    ? const SizedBox(
                        width: 21,
                        height: 21,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.softWhite,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_bag_outlined, size: 20),
                          SizedBox(width: 9),
                          Text(
                            'Buat Pesanan',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.turmericGold,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, size: 19, color: AppColors.heritageBrown),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.heritageBrown,
          ),
        ),
      ],
    );
  }
}

class _OrderLine extends StatelessWidget {
  const _OrderLine({
    required this.name,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  final String name;
  final int quantity;
  final num price;
  final num subtotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 37,
          height: 37,
          decoration: BoxDecoration(
            color: AppColors.warmSand,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(
            Icons.inventory_2_outlined,
            color: AppColors.heritageBrown,
            size: 19,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '$quantity x ${rupiah(price)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          rupiah(subtotal),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.heritageBrown,
          ),
        ),
      ],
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.warmSand,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 19, color: AppColors.heritageBrown),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.mutedBrown,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value.isEmpty ? 'Belum tersedia' : value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
