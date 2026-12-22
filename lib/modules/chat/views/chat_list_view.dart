import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../profile/widgets/user_avatar.dart';
import '../controllers/chat_controller.dart';

class ChatListView extends GetView<ChatListController> {
  const ChatListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EB),
      appBar: AppBar(
        backgroundColor: AppColors.heritageBrown,
        foregroundColor: AppColors.softWhite,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pesan',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.softWhite,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Percakapan dengan pembeli dan penjual',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: AppColors.softWhite,
              ),
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.heritageBrown),
          );
        }

        if (controller.chats.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: AppColors.warmSand,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: const Icon(
                      Icons.forum_outlined,
                      size: 38,
                      color: AppColors.heritageBrown,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Belum ada percakapan',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.heritageBrown,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Pesan dari pembeli atau penjual akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          itemCount: controller.chats.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final chat = controller.chats[i];
            final data = chat.data;
            final isBuyer = data['buyerId'] == controller.uid;

            final otherUid = isBuyer
                ? data['sellerId'] as String? ?? ''
                : data['buyerId'] as String? ?? '';

            final fallbackName = isBuyer
                ? 'Penjual'
                : data['buyerName'] as String? ?? 'Pembeli';

            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: otherUid.isEmpty
                  ? null
                  : FirebaseFirestore.instance
                        .collection('publicProfiles')
                        .doc(otherUid)
                        .snapshots(),
              builder: (context, snapshot) {
                final profile = snapshot.data?.data();
                final otherName = profile?['name'] as String? ?? fallbackName;
                final photoUrl = profile?['photoUrl'] as String?;

                final title = isBuyer
                    ? data['storeName'] as String? ?? 'Toko'
                    : otherName;

                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Get.toNamed(
                      AppRoutes.chatRoom,
                      arguments: {
                        'storeId': data['storeId'],
                        'storeName': data['storeName'],
                        'sellerId': data['sellerId'],
                        'buyerId': data['buyerId'],
                        'buyerName': data['buyerName'],
                      },
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderSand),
                      ),
                      child: Row(
                        children: [
                          UserAvatar(
                            name: otherName,
                            photoUrl: photoUrl,
                            radius: 27,
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.heritageBrown,
                                  ),
                                ),
                                if (isBuyer) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    otherName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.mutedBrown,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 7),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 13,
                                      color: AppColors.turmericGold,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        chat.lastMessage.isEmpty
                                            ? 'Mulai percakapan'
                                            : chat.lastMessage,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.mutedBrown,
                                          height: 1.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 22,
                            color: AppColors.mutedBrown,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      }),
    );
  }
}
