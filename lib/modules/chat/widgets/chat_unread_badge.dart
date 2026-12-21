
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_unread_controller.dart';

class ChatUnreadBadge extends StatelessWidget {
  const ChatUnreadBadge({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = Get.find<ChatUnreadController>().unreadCount.value;

      return Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: child,
      );
    });
  }
}
