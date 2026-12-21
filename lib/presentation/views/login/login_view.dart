import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../controller/auth_controller.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final RxBool _obscurePassword = true.obs;

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Perhatian',
        'Email dan password wajib diisi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.heritageBrown,
        colorText: AppColors.softWhite,
      );
      return;
    }

    await _authController.signIn(email: email, password: password);

    if (!mounted) return;

    final user = _authController.currentUser.value;

    if (user != null) {
      Get.offAllNamed(AppRoutes.homeForRole(user.activeRole));
    }
  }

  Future<void> _loginWithGoogle() async {
    final user = await _authController.signInWithGoogle();

    if (!mounted || user == null) return;

    Get.offAllNamed(AppRoutes.homeForRole(user.activeRole));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _fieldLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      label,
      style: bodyStyle(size: 13, w: FontWeight.w700, c: AppColors.charcoal),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(26, 30, 26, 22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/rupa_banten_logo.webp',
                      width: 124,
                      height: 124,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    'Selamat Datang!',
                    textAlign: TextAlign.center,
                    style: titleStyle(
                      size: 29,
                      c: AppColors.heritageBrown,
                      w: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Masuk dan temukan cerita lokal Banten.',
                    textAlign: TextAlign.center,
                    style: bodyStyle(size: 13, c: AppColors.mutedBrown),
                  ),
                  const SizedBox(height: 38),
                  _fieldLabel('Email'),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan email',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _fieldLabel('Password'),
                  Obx(
                    () => TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword.value,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        hintText: 'Masukkan password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: _obscurePassword.toggle,
                          icon: Icon(
                            _obscurePassword.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        // Reset password belum diaktifkan pada versi saat ini.
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.heritageBrown,
                      ),
                      child: Text(
                        'Lupa Password?',
                        style: bodyStyle(
                          size: 12,
                          w: FontWeight.w700,
                          c: AppColors.heritageBrown,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  Obx(
                    () => ElevatedButton(
                      onPressed: _authController.isLoading.value
                          ? null
                          : _login,
                      child: _authController.isLoading.value
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.softWhite,
                              ),
                            )
                          : const Text('Masuk'),
                    ),
                  ),

                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'ATAU',
                          style: bodyStyle(
                            size: 11,
                            w: FontWeight.w600,
                            c: AppColors.mutedBrown,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Obx(
                    () => OutlinedButton.icon(
                      onPressed: _authController.isLoading.value
                          ? null
                          : _loginWithGoogle,
                      icon: const Text(
                        'G',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF4285F4),
                        ),
                      ),
                      label: const Text('Masuk dengan Google'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.charcoal,
                        side: BorderSide(
                          color: AppColors.mutedBrown.withOpacity(0.35),
                        ),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 23),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun? ',
                        style: bodyStyle(size: 12, c: AppColors.mutedBrown),
                      ),
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.register),
                        child: Text(
                          'Daftar',
                          style: bodyStyle(
                            size: 12,
                            w: FontWeight.w800,
                            c: AppColors.heritageBrown,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
