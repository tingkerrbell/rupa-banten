import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../presentation/controller/auth_controller.dart';
import '../../../presentation/controller/notification_controller.dart';
import '../../chat/widgets/chat_unread_badge.dart';
import '../../profile/widgets/user_avatar.dart';

// ==========================================
// HEADER SIZE CONFIGURATION
// ==========================================

class _HeaderSize {
  // Ukuran dan posisi logo
  static const double logoHeight = 45;
  static const double logoVerticalOffset = 4;
  static const double logoHorizontalOffset = 0;
  // Posisi vertikal tombol header
  static const double actionVerticalOffset = 6;

  // Diameter lingkaran coklat notif & message
  static const double brownCircleSize = 35;

  // Diameter foto profil
  static const double avatar = 32;

  // Ukuran ikon masing-masing
  static const double notificationIcon = 25;
  static const double messageIcon = 22;

  // Jarak antar tombol
  static const double buttonSpacing = 3;
  static const double rightSpacing = 8;
}

class CatalogHeader extends StatelessWidget {
  const CatalogHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 70,
      toolbarHeight: kToolbarHeight,
      backgroundColor: const Color(0xFFFAF7F0),
      foregroundColor: AppColors.heritageBrown,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,

      actions: [
        Transform.translate(
          offset: const Offset(0, _HeaderSize.actionVerticalOffset),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // PROFILE
              Obx(() {
                final user = Get.find<AuthController>().currentUser.value;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _HeaderSize.buttonSpacing,
                  ),
                  child: IconButton(
                    tooltip: 'Profil Saya',
                    onPressed: () => Get.toNamed(AppRoutes.profile),
                    constraints: BoxConstraints.tightFor(
                      width: _HeaderSize.avatar,
                      height: _HeaderSize.avatar,
                    ),
                    padding: EdgeInsets.zero,
                    icon: UserAvatar(
                      name: user?.name ?? '?',
                      photoUrl: user?.photoUrl,
                      radius: _HeaderSize.avatar / 2,
                    ),
                  ),
                );
              }),

              // NOTIFICATION
              Obx(() {
                final count = Get.find<NotificationController>().unreadCount;

                return _HeaderCircleButton(
                  tooltip: 'Notifikasi',
                  onPressed: () => Get.toNamed(AppRoutes.notifications),
                  child: Badge(
                    isLabelVisible: count > 0,
                    label: Text(count > 99 ? '99+' : '$count'),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: _HeaderSize.notificationIcon,
                    ),
                  ),
                );
              }),

              // MESSAGE
              _HeaderCircleButton(
                tooltip: 'Pesan',
                onPressed: () => Get.toNamed(AppRoutes.chats),
                child: const ChatUnreadBadge(
                  child: Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.white,
                    size: _HeaderSize.messageIcon,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: _HeaderSize.rightSpacing),
      ],

      title: Transform.translate(
        offset: const Offset(
          _HeaderSize.logoHorizontalOffset,
          _HeaderSize.logoVerticalOffset,
        ),
        child: Image.asset(
          'assets/images/rupa_banten_logo_header.webp',
          height: _HeaderSize.logoHeight,
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
        ),
      ),
      titleSpacing: 16,
      centerTitle: false,
    );
  }
}

// ==========================================
// CIRCLE BUTTON
// ==========================================

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.child,
    required this.onPressed,
    required this.tooltip,
  });

  final Widget child;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _HeaderSize.buttonSpacing,
      ),
      child: SizedBox(
        width: _HeaderSize.brownCircleSize,
        height: _HeaderSize.brownCircleSize,
        child: Material(
          color: AppColors.heritageBrown,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
