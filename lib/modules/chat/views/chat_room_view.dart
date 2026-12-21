import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../presentation/controller/auth_controller.dart';
import '../../profile/widgets/user_avatar.dart';
import '../controllers/chat_controller.dart';

class ChatRoomView extends GetView<ChatRoomController> {
  const ChatRoomView({super.key});

  @override
  Widget build(BuildContext context) {
    final input = TextEditingController();
    final colors = Theme.of(context).colorScheme;

    final args = controller.args;
    final buyerId = args['buyerId'] as String? ?? controller.uid;
    final sellerId = args['sellerId'] as String;
    final otherUid = controller.uid == buyerId ? sellerId : buyerId;

    final currentUser = Get.find<AuthController>().currentUser.value;

    final profileStream = FirebaseFirestore.instance
        .collection('publicProfiles')
        .doc(otherUid)
        .snapshots();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: profileStream,
      builder: (context, snapshot) {
        final profile = snapshot.data?.data();

        final otherName =
            profile?['name'] as String? ??
            (controller.uid == buyerId
                ? 'Penjual'
                : args['buyerName'] as String? ?? 'Pembeli');

        final otherPhotoUrl = profile?['photoUrl'] as String?;

        final title = controller.uid == buyerId
            ? args['storeName'] as String? ?? 'Toko'
            : otherName;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                UserAvatar(
                  name: otherName,
                  photoUrl: otherPhotoUrl,
                  radius: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: Obx(() {
                  if (controller.messages.isEmpty) {
                    return const Center(
                      child: Text('Mulai percakapan dengan menyapa 👋'),
                    );
                  }

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(12),
                    itemCount: controller.messages.length,
                    itemBuilder: (_, i) {
                      final message = controller.messages[i];
                      final mine = message.senderId == controller.uid;

                      final senderName = mine
                          ? currentUser?.name ?? 'Saya'
                          : otherName;

                      final senderPhoto = mine
                          ? currentUser?.photoUrl
                          : otherPhotoUrl;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: mine
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (!mine) ...[
                              UserAvatar(
                                name: senderName,
                                photoUrl: senderPhoto,
                                radius: 16,
                              ),
                              const SizedBox(width: 7),
                            ],
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.68,
                                ),
                                decoration: BoxDecoration(
                                  color: mine
                                      ? colors.primary
                                      : colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(16),
                                    topRight: const Radius.circular(16),
                                    bottomLeft: Radius.circular(mine ? 16 : 4),
                                    bottomRight: Radius.circular(mine ? 4 : 16),
                                  ),
                                ),
                                child: Text(
                                  message.text,
                                  style: TextStyle(
                                    color: mine
                                        ? colors.onPrimary
                                        : colors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                            if (mine) ...[
                              const SizedBox(width: 7),
                              UserAvatar(
                                name: senderName,
                                photoUrl: senderPhoto,
                                radius: 16,
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: input,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (value) {
                            controller.send(value);
                            input.clear();
                          },
                          decoration: InputDecoration(
                            hintText: 'Tulis pesan...',
                            filled: true,
                            fillColor: colors.surfaceContainerHighest,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        icon: const Icon(Icons.send_rounded),
                        onPressed: () {
                          controller.send(input.text);
                          input.clear();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
