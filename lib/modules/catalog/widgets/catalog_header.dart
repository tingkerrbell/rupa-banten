
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../presentation/controller/auth_controller.dart';
import '../../../presentation/views/notifications/widgets/notification_action_button.dart';
import '../../chat/widgets/chat_unread_badge.dart';
import '../../profile/widgets/user_avatar.dart';

class CatalogHeader extends StatelessWidget {
  const CatalogHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;

    return SliverAppBar(
      pinned: true,
      expandedHeight: 170,
      backgroundColor: s.primary,
      foregroundColor: s.onPrimary,
      surfaceTintColor: Colors.transparent,
      actions: [
        Obx(() {
          final user = Get.find<AuthController>().currentUser.value;

          return IconButton(
            tooltip: 'Profil Saya',
            onPressed: () => Get.toNamed(AppRoutes.profile),
            icon: UserAvatar(
              name: user?.name ?? '?',
              photoUrl: user?.photoUrl,
              radius: 16,
            ),
          );
        }),
        const NotificationActionButton(),
        IconButton(
          tooltip: 'Pesan',
          onPressed: () => Get.toNamed(AppRoutes.chats),
          icon: const ChatUnreadBadge(
            child: Icon(Icons.chat_bubble_outline),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(
          start: 16,
          bottom: 14,
        ),
        title: Text(
          'Rupa Banten',
          style: titleStyle(size: 23, c: Colors.white).copyWith(
            shadows: const [
              Shadow(
                color: Colors.black54,
                blurRadius: 6,
                offset: Offset(1, 2),
              ),
            ],
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                s.primary,
                Color.alphaBlend(Colors.black26, s.primary),
              ],
            ),
          ),
          alignment: Alignment.bottomLeft,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 52),
          child: Text(
            'Karya pilihan pengrajin & UMKM lokal Banten,\nlangsung ke tanganmu.',
            style: bodyStyle(
              size: 13,
              c: s.onPrimary.withOpacity(0.9),
              h: 1.35,
            ),
          ),
        ),
      ),
    );
  }
}
