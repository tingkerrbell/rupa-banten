
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../presentation/controller/auth_controller.dart';
import '../../../presentation/views/seller/utils/product_photo_service.dart';

class ProfileController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();
  final ProductPhotoService _photoService = ProductPhotoService();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  final Rxn<PickedProductPhoto> previewPhoto = Rxn<PickedProductPhoto>();
  final RxBool isSaving = false.obs;
  final RxBool isEditing = false.obs;

  @override
  void onInit() {
    super.onInit();
    syncProfileFields();
  }

  void syncProfileFields() {
    final user = _authController.currentUser.value;
    if (user == null) return;

    nameController.text = user.name;
    phoneController.text = user.phone ?? '';
  }

  void startEditing() {
    syncProfileFields();
    isEditing.value = true;
  }

  void cancelEditing() {
    syncProfileFields();
    isEditing.value = false;
  }

  Future<void> saveProfile() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty) {
      _showError('Nama tidak boleh kosong.');
      return;
    }

    if (phone.isNotEmpty &&
        !RegExp(r'^[0-9+]{8,15}$').hasMatch(phone.replaceAll(' ', ''))) {
      _showError('Nomor telepon tidak valid.');
      return;
    }

    try {
      isSaving.value = true;

      await _authController.updateProfile(
        name: name,
        phone: phone.isEmpty ? null : phone,
      );

      isEditing.value = false;

      Get.snackbar(
        'Berhasil',
        'Profil berhasil diperbarui.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      _showError(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> pickPhoto() async {
    try {
      final photo = await _photoService.pickPhoto(PhotoSource.gallery);
      if (photo == null) return;

      previewPhoto.value = photo;
    } on ProductPhotoException catch (e) {
      _showError(e.message);
    } catch (e) {
      debugPrint('Pick profile photo error: $e');
      _showError('Gagal memilih foto. Silakan coba lagi.');
    }
  }

  void cancelPreview() {
    previewPhoto.value = null;
  }

  Future<void> savePhoto() async {
    final photo = previewPhoto.value;
    final user = _authController.currentUser.value;

    if (photo == null || user == null) return;

    try {
      isSaving.value = true;

      final uploaded = await _photoService.uploadProductPhoto(
        sellerUid: user.uid,
        productId: 'profile',
        photo: photo,
      );

      try {
        await _authController.updateProfilePhoto(uploaded.url);
      } catch (_) {
        await _photoService.deletePath(uploaded.path);
        rethrow;
      }

      final oldUrl = user.photoUrl;
      previewPhoto.value = null;

      if (oldUrl != null && oldUrl.isNotEmpty) {
        await _photoService.deleteByUrl(oldUrl, ownerUid: user.uid);
      }

      Get.snackbar(
        'Berhasil',
        'Foto profil berhasil diperbarui.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on ProductPhotoException catch (e) {
      _showError(e.message);
    } catch (e) {
      debugPrint('Save profile photo error: $e');
      _showError(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> removePhoto() async {
    final user = _authController.currentUser.value;

    if (user == null || user.photoUrl == null || user.photoUrl!.isEmpty) {
      return;
    }

    try {
      isSaving.value = true;

      final oldUrl = user.photoUrl!;

      await _authController.updateProfilePhoto(null);
      previewPhoto.value = null;

      await _photoService.deleteByUrl(oldUrl, ownerUid: user.uid);

      Get.snackbar(
        'Berhasil',
        'Foto profil berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Remove profile photo error: $e');
      _showError(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isSaving.value = false;
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Gagal',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    previewPhoto.value = null;
    super.onClose();
  }
}
