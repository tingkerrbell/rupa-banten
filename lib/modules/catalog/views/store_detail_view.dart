// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_network_image.dart';
import '../controllers/store_controller.dart';

class StoreDetailView extends GetView<StoreDetailController> {
  const StoreDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      appBar: AppBar(
        title: const Text('Detail Toko'),
        backgroundColor: const Color(0xFFFAF7F0),
        actions: [
          IconButton(
            tooltip: 'Chat toko',
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              final st = controller.store.value;
              if (st == null) return;
              Get.toNamed(AppRoutes.chatRoom, arguments: {
                'storeId': st.id,
                'storeName': st.name,
                'sellerId': st.ownerId, // sesuaikan nama field pemilik toko
              });
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.error.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.error.value),
                TextButton(
                  onPressed: controller.load,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }

        final s = controller.store.value!;

        return ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            AppNetworkImage(
              url: s.imageUrl,
              width: double.infinity,
              height: 200,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF3D302A),
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(s.address),
                  if (s.description != null) ...[
                    const SizedBox(height: 8),
                    Text(s.description!),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    'Produk',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3D302A),
                    ),
                  ),
                ],
              ),
            ),

            if (controller.products.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Toko ini belum punya produk.'),
              ),

            // DAFTAR PRODUK
            for (final p in controller.products)
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 7,
                ),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Get.toNamed(
                    AppRoutes.productDetail,
                    arguments: p.id,
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AppNetworkImage(
                          url: p.imageUrls.isEmpty
                              ? null
                              : p.imageUrls.first,
                          width: 85,
                          height: 85,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3D302A),
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              rupiah(p.price),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF68483A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: Color(0xFF68483A),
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