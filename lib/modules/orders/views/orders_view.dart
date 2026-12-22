
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../catalog/widgets/catalog_bottom_nav.dart';
import '../../catalog/widgets/state_message.dart';
import '../controllers/orders_controller.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  Color _statusColor(String status) {
    final value = status.toLowerCase();

    if (value.contains('selesai')) {
      return const Color(0xFF42613B);
    }

    if (value.contains('batal') || value.contains('tolak')) {
      return const Color(0xFFAC3E32);
    }

    if (value.contains('tunggu') || value.contains('pending')) {
      return const Color(0xFFB7791F);
    }

    if (value.contains('proses') || value.contains('kirim')) {
      return const Color(0xFF8A4D2E);
    }

    return const Color(0xFF68412B);
  }

  Widget _productImage(String? imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 88,
        height: 88,
        color: const Color(0xFFF1E6D8),
        child: imageUrl != null && imageUrl.trim().isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: 88,
                height: 88,
                errorBuilder: (_, __, ___) {
                  return _imageFallback();
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF8A5945),
                      ),
                    ),
                  );
                },
              )
            : _imageFallback(),
      ),
    );
  }

  Widget _imageFallback() {
    return const Center(
      child: Icon(
        Icons.shopping_bag_rounded,
        size: 34,
        color: Color(0xFF8A5945),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EBDD),
      appBar: const AppPageHeader(
        title: 'Pesanan Saya',
        icon: Icons.receipt_long_rounded,
      ),
      bottomNavigationBar: const CatalogBottomNav(
        selectedIndex: 3,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF542F1D),
            ),
          );
        }

        if (controller.error.value.isNotEmpty) {
          return Center(
            child: StateMessage(
              icon: Icons.wifi_off_rounded,
              title: 'Oops, ada kendala',
              message: controller.error.value,
              actionLabel: 'Coba lagi',
              onAction: controller.load,
            ),
          );
        }

        if (controller.orders.isEmpty) {
          return Center(
            child: StateMessage(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada pesanan',
              message:
                  'Pesananmu akan muncul di sini setelah kamu berbelanja.',
              actionLabel: 'Mulai belanja',
              onAction: Get.back,
            ),
          );
        }

        return RefreshIndicator(
          color: const Color(0xFF542F1D),
          onRefresh: controller.load,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            itemCount: controller.orders.length,
            itemBuilder: (_, i) {
              final o = controller.orders[i];
              final sisa = o.items.length - 1;
              final status = statusLabel(o.status);
              final statusColor = _statusColor(status);

              final imageUrl = o.items.isNotEmpty
                  ? o.items.first.imageUrl
                  : null;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFD8C4AD),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF542F1D)
                          .withOpacity(0.09),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        // AKSEN SISI KIRI
                        Container(
                          width: 6,
                          color: const Color(0xFF542F1D),
                        ),

                        Expanded(
                          child: InkWell(
                            onTap: () => Get.toNamed(
                              AppRoutes.orderDetail,
                              arguments: o,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  // INFORMASI PRODUK
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _productImage(imageUrl),

                                      const SizedBox(width: 13),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // STATUS
                                            Container(
                                              padding:
                                                  const EdgeInsets
                                                      .symmetric(
                                                horizontal: 9,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: statusColor,
                                                borderRadius:
                                                    BorderRadius
                                                        .circular(7),
                                              ),
                                              child: Text(
                                                status.toUpperCase(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight:
                                                      FontWeight.w900,
                                                  letterSpacing: 0.3,
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 9),

                                            // NAMA PRODUK
                                            Text(
                                              o.items.isEmpty
                                                  ? 'Pesanan'
                                                  : o.items.first
                                                      .productName,
                                              maxLines: 2,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight:
                                                    FontWeight.w900,
                                                height: 1.25,
                                                color:
                                                    Color(0xFF542F1D),
                                              ),
                                            ),

                                            if (sisa > 0) ...[
                                              const SizedBox(height: 5),
                                              Text(
                                                '+$sisa produk lainnya',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight:
                                                      FontWeight.w700,
                                                  color:
                                                      Color(0xFF89766A),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  // TANGGAL PESANAN
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8F2E9),
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_month_rounded,
                                          size: 16,
                                          color: Color(0xFF9A6336),
                                        ),
                                        const SizedBox(width: 7),
                                        Text(
                                          tanggal(o.createdAt),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF6D5A4C),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 13),

                                  // TOTAL PEMBAYARAN
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 13,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF542F1D),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Expanded(
                                          child: Text(
                                            'TOTAL PEMBAYARAN',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.5,
                                              color: Color(0xFFEBD5B5),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            rupiah(o.total),
                                            textAlign: TextAlign.end,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFFFFD58A),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 13),

                                  // LIHAT DETAIL
                                  const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        'LIHAT DETAIL PESANAN',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.4,
                                          color: Color(0xFF8A4D2E),
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 17,
                                        color: Color(0xFF8A4D2E),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
