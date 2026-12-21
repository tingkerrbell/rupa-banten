import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../profile/widgets/user_avatar.dart';
import '../controllers/chat_controller.dart';

class ChatListView extends GetView<ChatListController> {
  const ChatListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesan')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.chats.isEmpty) {
          return const Center(child: Text('Belum ada percakapan.'));
        }

        return ListView.separated(
          itemCount: controller.chats.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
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

                return ListTile(
                  leading: UserAvatar(
                    name: otherName,
                    photoUrl: photoUrl,
                    radius: 26,
                  ),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (isBuyer)
                        Text(
                          otherName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                    ],
                  ),
                  subtitle: Text(
                    chat.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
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
                );
              },
            );
          },
        );
      }),
    );
  }
}
