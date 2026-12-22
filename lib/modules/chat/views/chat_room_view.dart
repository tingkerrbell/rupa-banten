import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../presentation/controller/auth_controller.dart';
import '../../profile/widgets/user_avatar.dart';
import '../controllers/chat_controller.dart';

class ChatRoomView extends GetView<ChatRoomController> {
  const ChatRoomView({super.key});

  @override
  Widget build(BuildContext context) {
    final input = TextEditingController();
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
          backgroundColor: const Color(0xFFF7F3EB),
          appBar: AppBar(
            backgroundColor: AppColors.heritageBrown,
            foregroundColor: AppColors.softWhite,
            elevation: 0,
            titleSpacing: 0,
            title: Row(
              children: [
                UserAvatar(
                  name: otherName,
                  photoUrl: otherPhotoUrl,
                  radius: 19,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.softWhite,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        otherName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.softWhite.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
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
                    return Center(
                      child: Container(
                        margin: const EdgeInsets.all(24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 22,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.borderSand),
                        ),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 34,
                              color: AppColors.heritageBrown,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Belum ada percakapan',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.heritageBrown,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Mulai percakapan dengan menyapa 👋',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedBrown,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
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

                      final bubbleColor = mine
                          ? AppColors.heritageBrown
                          : Colors.white;

                      final textColor = mine
                          ? AppColors.softWhite
                          : AppColors.charcoal;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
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
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.70,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: bubbleColor,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(18),
                                    topRight: const Radius.circular(18),
                                    bottomLeft: Radius.circular(mine ? 18 : 5),
                                    bottomRight: Radius.circular(mine ? 5 : 18),
                                  ),
                                  border: mine
                                      ? null
                                      : Border.all(color: AppColors.borderSand),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.045,
                                      ),
                                      blurRadius: 5,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  message.text,
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 13.5,
                                    height: 1.45,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            if (mine) ...[
                              const SizedBox(width: 8),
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
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: AppColors.borderSand),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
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
                            hintStyle: const TextStyle(
                              color: AppColors.mutedBrown,
                              fontSize: 13,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F3EB),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 13,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: AppColors.borderSand,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: AppColors.heritageBrown,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      SizedBox(
                        height: 46,
                        width: 46,
                        child: IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.heritageBrown,
                            foregroundColor: AppColors.softWhite,
                          ),
                          icon: const Icon(Icons.send_rounded, size: 20),
                          onPressed: () {
                            controller.send(input.text);
                            input.clear();
                          },
                        ),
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
