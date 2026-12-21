import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../controller/auth_controller.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final RxBool _obscurePassword = true.obs;

  String _selectedRole = 'buyer';

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Perhatian',
        'Semua field wajib diisi.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (password.length < 6) {
      Get.snackbar(
        'Perhatian',
        'Password minimal 6 karakter.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final success = await _authController.signUp(
      name: name,
      email: email,
      password: password,
      role: _selectedRole,
    );

    if (success && mounted) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<void> _registerWithGoogle() async {
    final user = await _authController.signInWithGoogle(
      role: _selectedRole,
      activateRole: true,
    );

    if (!mounted || user == null) return;

    Get.offAllNamed(AppRoutes.homeForRole(user.activeRole));
  }

  Widget _fieldLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      label,
      style: bodyStyle(size: 13, w: FontWeight.w700, c: AppColors.charcoal),
    ),
  );

  Widget _buildRoleOption({
    required String role,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final isSelected = _selectedRole == role;

    return InkWell(
      onTap: () => setState(() => _selectedRole = role),
      borderRadius: BorderRadius.circular(15),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF8F1) : AppColors.softWhite,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppColors.heritageBrown : AppColors.borderSand,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.warmSand
                    : const Color(0xFFF7F3EF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.heritageBrown, size: 21),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: bodyStyle(
                      size: 14,
                      w: FontWeight.w800,
                      c: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: bodyStyle(
                      size: 11,
                      c: AppColors.mutedBrown,
                      h: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: isSelected
                  ? AppColors.heritageBrown
                  : AppColors.borderSand,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      appBar: AppBar(
        title: Text(
          'Daftar Akun',
          style: titleStyle(size: 20, c: AppColors.heritageBrown),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/rupa_banten_logo.webp',
                      width: 102,
                      height: 102,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bergabung dengan\nRupa Banten',
                    textAlign: TextAlign.center,
                    style: titleStyle(
                      size: 26,
                      c: AppColors.heritageBrown,
                      w: FontWeight.w700,
                      h: 1.12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Buat akun untuk mulai menjelajahi produk lokal Banten.',
                    textAlign: TextAlign.center,
                    style: bodyStyle(
                      size: 12,
                      c: AppColors.mutedBrown,
                      h: 1.45,
                    ),
                  ),
                  const SizedBox(height: 27),
                  _fieldLabel('Nama Lengkap'),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan nama lengkap',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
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
                  const SizedBox(height: 16),
                  _fieldLabel('Password'),
                  Obx(
                    () => TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword.value,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: 'Minimal 6 karakter',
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
                  const SizedBox(height: 22),
                  _fieldLabel('Daftar Sebagai'),
                  _buildRoleOption(
                    role: 'buyer',
                    title: 'Pembeli',
                    description: 'Jelajahi dan beli produk UMKM lokal Banten.',
                    icon: Icons.shopping_bag_outlined,
                  ),
                  const SizedBox(height: 10),
                  _buildRoleOption(
                    role: 'seller',
                    title: 'Penjual',
                    description: 'Kelola toko dan jual produk lokal Banten.',
                    icon: Icons.storefront_outlined,
                  ),
                  const SizedBox(height: 24),
                  Obx(
                    () => ElevatedButton(
                      onPressed: _authController.isLoading.value
                          ? null
                          : _register,
                      child: _authController.isLoading.value
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.softWhite,
                              ),
                            )
                          : const Text('Daftar'),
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
                          : _registerWithGoogle,
                      icon: const Text(
                        'G',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF4285F4),
                        ),
                      ),
                      label: const Text('Daftar dengan Google'),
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
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
                        style: bodyStyle(size: 12, c: AppColors.mutedBrown),
                      ),
                      GestureDetector(
                        onTap: () => Get.offNamed(AppRoutes.login),
                        child: Text(
                          'Masuk',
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
