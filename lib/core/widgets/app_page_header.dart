
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';

class AppPageHeader extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onBack;

  const AppPageHeader({
    super.key,
    required this.title,
    required this.icon,
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      backgroundColor: AppColors.heritageBrown,
      elevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: true,
      leadingWidth: 64,

      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF6B4937),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.softWhite,
                size: 28,
              ),
              onPressed: onBack ?? () => Get.back(),
            ),
          ),
        ),
      ),

      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppColors.turmericGold,
            size: 22,
          ),
          const SizedBox(width: 9),
          Text(title),
        ],
      ),
    );
  }
}
