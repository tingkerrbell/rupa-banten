import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../presentation/views/notifications/widgets/notification_action_button.dart';
import '../../../presentation/controller/auth_controller.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../app/routes/app_routes.dart';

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
        const NotificationActionButton(),
        IconButton(
          tooltip: 'Pesan',
          icon: const Icon(Icons.chat_bubble_outline),
          onPressed: () => Get.toNamed(AppRoutes.chats),
        ),
        IconButton(
          tooltip: 'Keluar',
          icon: const Icon(Icons.logout),
          onPressed: _confirmLogout,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(start: 16, bottom: 14),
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
              colors: [s.primary, Color.alphaBlend(Colors.black26, s.primary)],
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

  void _confirmLogout() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Keluar akun?', style: titleStyle(size: 21)),
        content: Text(
          'Kamu perlu masuk lagi untuk berbelanja.',
          style: bodyStyle(size: 14),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text('Batal', style: bodyStyle(w: FontWeight.w700)),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              Get.find<AuthController>().signOut();
            },
            child: Text(
              'Keluar',
              style: bodyStyle(c: Colors.white, w: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
