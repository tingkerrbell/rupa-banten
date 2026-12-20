
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../controller/auth_controller.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final authController = Get.find<AuthController>();

    // Pastikan splash tampil minimal 5 detik
    await Future.wait([
      authController.restoreSession(),
      Future.delayed(const Duration(seconds: 5)),
    ]);

    if (!mounted) return;

    final currentUser = authController.currentUser.value;

    // Arahkan pengguna sesuai status login dan role
    if (currentUser != null) {
      Get.offAllNamed(
        AppRoutes.homeForRole(currentUser.activeRole),
      );
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background foto Baduy
          Image.asset(
            'assets/images/baduy_weaving.webp',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),

          // Overlay untuk meningkatkan keterbacaan teks
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.12),
                  AppColors.heritageBrown.withValues(alpha: 0.52),
                  AppColors.heritageBrown.withValues(alpha: 0.88),
                ],
              ),
            ),
          ),

          // Konten splash
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 30, 28, 34),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Logo tanpa container atau background putih
                  Image.asset(
                    'assets/images/rupa_banten_logo_splash.webp',
                    width: 182,
                    height: 182,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 23),

                  // Headline
                  Text(
                    'Cerita Lokal,\nKarya Istimewa.',
                    textAlign: TextAlign.center,
                    style: titleStyle(
                      size: 29,
                      c: AppColors.softWhite,
                      w: FontWeight.w700,
                      h: 1.12,
                    ),
                  ),

                  const SizedBox(height: 9),

                  // Deskripsi
                  Text(
                    'Temukan ragam karya dan rasa dari Banten.',
                    textAlign: TextAlign.center,
                    style: bodyStyle(
                      size: 12,
                      c: AppColors.softWhite.withValues(alpha: 0.9),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Loading indicator
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.softWhite,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
