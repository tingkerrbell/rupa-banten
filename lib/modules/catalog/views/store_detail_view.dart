import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../chat/widgets/chat_unread_badge.dart';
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
            icon: const ChatUnreadBadge(child: Icon(Icons.chat_bubble_outline)),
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

        final store = controller.store.value!;

        return ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('publicProfiles')
                  .doc(store.ownerId)
                  .snapshots(),
              builder: (context, snapshot) {
                final profile = snapshot.data?.data();
                final ownerPhoto = profile?['photoUrl'] as String?;

                return AppNetworkImage(
                  url: store.imageUrl?.isNotEmpty == true
                      ? store.imageUrl
                      : ownerPhoto,
                  width: double.infinity,
                  height: 200,
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF3D302A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(store.address),
                  if (store.description != null) ...[
                    const SizedBox(height: 8),
                    Text(store.description!),
                  ],
                  const SizedBox(height: 22),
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
            for (final product in controller.products)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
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
                    arguments: product.id,
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AppNetworkImage(
                          url: product.imageUrls.isEmpty
                              ? null
                              : product.imageUrls.first,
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
                              product.name,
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
                              rupiah(product.price),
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
