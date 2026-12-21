import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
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
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final c = controller.chats[i];
            final d = c.data;
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.storefront_outlined)),
              title: Text(c.titleFor(controller.uid)),
              subtitle: Text(c.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => Get.toNamed(AppRoutes.chatRoom, arguments: {
                'storeId': d['storeId'],
                'storeName': d['storeName'],
                'sellerId': d['sellerId'],
                'buyerId': d['buyerId'],
                'buyerName': d['buyerName'],
              }),
            );
          },
        );
      }),
    );
  }
}