
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../presentation/controller/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../widgets/user_avatar.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  Future<void> _confirmLogout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Keluar akun?'),
        content: const Text('Yakin ingin keluar dari akun Rupa Banten?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            onPressed: () => Get.back(result: true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await Get.find<AuthController>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.ivoryCream,
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            color: AppColors.heritageBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.ivoryCream,
        foregroundColor: AppColors.heritageBrown,
        elevation: 0,
      ),
      body: Obx(() {
        final user = authController.currentUser.value;

        if (user == null) {
          return const Center(
            child: Text('Data pengguna tidak ditemukan.'),
          );
        }

        final preview = controller.previewPhoto.value;
        final isSaving = controller.isSaving.value;
        final isEditing = controller.isEditing.value;

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 12),
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  preview != null
                      ? CircleAvatar(
                          radius: 64,
                          backgroundColor: AppColors.warmSand,
                          backgroundImage: FileImage(File(preview.path)),
                        )
                      : UserAvatar(
                          name: user.name,
                          photoUrl: user.photoUrl,
                          radius: 64,
                        ),
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.heritageBrown,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: isSaving ? null : controller.pickPhoto,
                      icon: const Icon(
                        Icons.camera_alt_outlined,
                        color: AppColors.softWhite,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                user.name,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppColors.heritageBrown,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                user.email,
                style: const TextStyle(color: AppColors.mutedBrown),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Chip(
                label: Text(user.activeRole.toUpperCase()),
                backgroundColor: AppColors.warmSand,
                labelStyle: const TextStyle(
                  color: AppColors.heritageBrown,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (preview != null) ...[
              const Text(
                'Preview foto profil',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.heritageBrown,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isSaving ? null : controller.cancelPreview,
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: isSaving ? null : controller.savePhoto,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.heritageBrown,
                        foregroundColor: AppColors.softWhite,
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.softWhite,
                              ),
                            )
                          : const Text('Simpan foto'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : controller.pickPhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Pilih foto profil'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.heritageBrown,
                    foregroundColor: AppColors.softWhite,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (user.photoUrl?.isNotEmpty == true) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: isSaving ? null : controller.removePhoto,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus foto profil'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ],

            const SizedBox(height: 24),
            const Divider(color: AppColors.borderSand),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Informasi Pribadi',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.heritageBrown,
                  ),
                ),
                if (!isEditing)
                  TextButton.icon(
                    onPressed: controller.startEditing,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            if (isEditing) ...[
              TextField(
                controller: controller.nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller.phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor telepon',
                  hintText: 'Contoh: 081234567890',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isSaving ? null : controller.cancelEditing,
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: isSaving ? null : controller.saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.heritageBrown,
                        foregroundColor: AppColors.softWhite,
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.softWhite,
                              ),
                            )
                          : const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              _ProfileInfo(
                icon: Icons.person_outline,
                label: 'Nama',
                value: user.name,
              ),
              _ProfileInfo(
                icon: Icons.email_outlined,
                label: 'Email',
                value: user.email,
              ),
              _ProfileInfo(
                icon: Icons.phone_outlined,
                label: 'Nomor telepon',
                value: user.phone?.isNotEmpty == true
                    ? user.phone!
                    : 'Belum ditambahkan',
              ),
            ],

            const SizedBox(height: 36),
            const Divider(color: AppColors.borderSand),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: isSaving ? null : _confirmLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Keluar dari Akun'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      }),
    );
  }
}

class _ProfileInfo extends StatelessWidget {
  const _ProfileInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.terracotta),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.mutedBrown,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          color: AppColors.charcoal,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
