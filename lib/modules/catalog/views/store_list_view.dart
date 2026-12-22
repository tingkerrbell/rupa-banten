import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/app_page_header.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/widgets/app_network_image.dart';
import '../controllers/store_controller.dart';
import '../../catalog/widgets/catalog_bottom_nav.dart';

class StoreListView extends GetView<StoreListController> {
  const StoreListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      appBar: const AppPageHeader(
        title: 'Toko UMKM',
        icon: Icons.storefront_rounded,
      ),
      bottomNavigationBar: const CatalogBottomNav(selectedIndex: 1),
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

        if (controller.stores.isEmpty) {
          return const Center(child: Text('Belum ada toko.'));
        }

        return Column(
          children: [
            if (controller.userLoc.value?.isReal == false)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'GPS tidak aktif, memakai lokasi Cilegon.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.stores.length,
                itemBuilder: (_, i) {
                  final s = controller.stores[i];
                  final km = controller.distances[s.id];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () =>
                          Get.toNamed(AppRoutes.storeDetail, arguments: s.id),
                      child: Row(
                        children: [
                          // Foto profil penjual
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child:
                                StreamBuilder<
                                  DocumentSnapshot<Map<String, dynamic>>
                                >(
                                  stream: FirebaseFirestore.instance
                                      .collection('publicProfiles')
                                      .doc(s.ownerId)
                                      .snapshots(),
                                  builder: (context, snapshot) {
                                    final ownerPhoto =
                                        snapshot.data?.data()?['photoUrl']
                                            as String?;

                                    return AppNetworkImage(
                                      url: ownerPhoto,
                                      width: 72,
                                      height: 72,
                                    );
                                  },
                                ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF3D302A),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  s.address,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                                if (km != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on,
                                          size: 14,
                                          color: Color(0xFF68483A),
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          '${km.toStringAsFixed(1)} km dari kamu',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF68483A),
                                          ),
                                        ),
                                      ],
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
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
