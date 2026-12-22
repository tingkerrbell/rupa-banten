import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../chat/widgets/chat_unread_badge.dart';
import '../controllers/store_controller.dart';

class StoreDetailView extends GetView<StoreDetailController> {
  const StoreDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      appBar: AppPageHeader(
        title: 'Detail Toko',
        icon: Icons.storefront_rounded,
        actions: [
          IconButton(
            tooltip: 'Chat toko',
            icon: const ChatUnreadBadge(
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                color: Colors.white,
              ),
            ),
            onPressed: () {
              final store = controller.store.value;
              if (store == null) return;

              Get.toNamed(
                AppRoutes.chatRoom,
                arguments: {
                  'storeId': store.id,
                  'storeName': store.name,
                  'sellerId': store.ownerId,
                },
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF68483A)),
          );
        }

        if (controller.error.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.error.value, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: controller.load,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF68483A),
                  ),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final store = controller.store.value;
        if (store == null) {
          return const Center(child: Text('Data toko tidak ditemukan.'));
        }

        return ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('publicProfiles')
                  .doc(store.ownerId)
                  .snapshots(),
              builder: (context, snapshot) {
                final profile = snapshot.data?.data();
                final ownerPhoto = profile?['photoUrl'] as String?;

                return Stack(
                  children: [
                    AppNetworkImage(
                      url: store.imageUrl?.isNotEmpty == true
                          ? store.imageUrl
                          : ownerPhoto,
                      width: double.infinity,
                      height: 220,
                    ),
                    Positioned(
                      left: 16,
                      bottom: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3D302A).withAlpha(220),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              color: Color(0xFFE4B84F),
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'UMKM Lokal Banten',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF3D302A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 18,
                        color: Color(0xFF9B663F),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          store.address,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Color(0xFF76665A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (store.description?.trim().isNotEmpty == true) ...[
                    const SizedBox(height: 14),
                    Text(
                      store.description!,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: Color(0xFF59483D),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 23,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9AD55),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Produk Toko',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF3D302A),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${controller.products.length} produk',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF8A7462),
                    ),
                  ),
                ],
              ),
            ),

            if (controller.products.isEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE9DFD1)),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 38,
                      color: Color(0xFF9B806A),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Toko ini belum punya produk.',
                      style: TextStyle(
                        color: Color(0xFF76665A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            for (final product in controller.products)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE9DFD1)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3D302A).withAlpha(12),
                      blurRadius: 9,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Get.toNamed(
                    AppRoutes.productDetail,
                    arguments: product.id,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(11),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: AppNetworkImage(
                            url: product.imageUrls.isEmpty
                                ? null
                                : product.imageUrls.first,
                            width: 88,
                            height: 88,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF3D302A),
                                ),
                              ),
                              const SizedBox(height: 9),
                              Text(
                                rupiah(product.price),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF8A542E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 15,
                          color: Color(0xFF8A542E),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}
