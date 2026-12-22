import 'dart:async';

import '../../core/theme/app_colors.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../core/services/cart_sync_service.dart';
import '../../core/services/notification_service.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/device_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final CartSyncService _cartSyncService = Get.find<CartSyncService>();
  final DeviceRepository _deviceRepository = Get.find<DeviceRepository>();
  final NotificationService _notificationService =
      Get.find<NotificationService>();

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxBool isLoading = false.obs;

  StreamSubscription<String?>? _installationIdSubscription;

  bool get isLoggedIn => currentUser.value != null;

  @override
  void onInit() {
    super.onInit();
    _listenForInstallationId();
  }

  void _listenForInstallationId() {
    _installationIdSubscription = _notificationService.installationIdChanges
        .listen((id) {
          final user = currentUser.value;

          if (id != null && user != null) {
            unawaited(_saveDevice(user, id));
          }
        });

    final id = _notificationService.installationId;
    final user = currentUser.value;

    if (id != null && user != null) {
      unawaited(_saveDevice(user, id));
    }
  }

  Future<void> updateProfile({
    required String name,
    required String? phone,
  }) async {
    final user = currentUser.value;

    if (user == null) {
      throw Exception('Sesi pengguna tidak ditemukan.');
    }

    final updatedUser = UserModel(
      uid: user.uid,
      name: name.trim(),
      email: user.email,
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
      photoUrl: user.photoUrl,
      roles: user.roles,
      activeRole: user.activeRole,
      createdAt: user.createdAt,
      updatedAt: DateTime.now(),
    );

    await _authRepository.updateUser(updatedUser);
    currentUser.value = updatedUser;
  }

  Future<void> updateProfilePhoto(String? photoUrl) async {
    final user = currentUser.value;

    if (user == null) {
      throw Exception('Sesi pengguna tidak ditemukan.');
    }

    final updatedUser = UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      phone: user.phone,
      photoUrl: photoUrl,
      roles: user.roles,
      activeRole: user.activeRole,
      createdAt: user.createdAt,
      updatedAt: DateTime.now(),
    );

    await _authRepository.updateUser(updatedUser);
    currentUser.value = updatedUser;
  }

  Future<void> _saveDevice(UserModel user, String installationId) async {
    try {
      await _deviceRepository.saveDevice(
        uid: user.uid,
        installationId: installationId,
        platform: _notificationService.platform,
      );

      debugPrint('Device registered for user: ${user.uid}');
    } catch (e) {
      debugPrint('Save device error: $e');
    }
  }

  Future<void> _removeCurrentDevice(UserModel user) async {
    try {
      final id = _notificationService.installationId;

      if (id == null) return;

      await _deviceRepository.removeDevice(uid: user.uid, installationId: id);

      debugPrint('Device unregistered for user: ${user.uid}');
    } catch (e) {
      debugPrint('Remove device error: $e');
    }
  }

  // Proses tambahan tidak boleh menggagalkan autentikasi.
  void _runPostAuthTasks(UserModel user) {
    final id = _notificationService.installationId;

    if (id != null) {
      unawaited(_saveDevice(user, id));
    }

    if (user.roles.contains('buyer')) {
      try {
        _cartSyncService.startListening(user.uid);
        unawaited(_syncCartSafely(user.uid));
      } catch (e) {
        debugPrint('Start cart sync error: $e');
      }
    }
  }

  Future<void> _syncCartSafely(String uid) async {
    try {
      await _cartSyncService.syncCart(uid);
    } catch (e) {
      debugPrint('Cart sync error: $e');
    }
  }

  Future<void> restoreSession() async {
    try {
      isLoading.value = true;

      final user = await _authRepository.getCurrentUser();
      currentUser.value = user;

      if (user != null) {
        _runPostAuthTasks(user);
      }
    } catch (e) {
      currentUser.value = null;
      debugPrint('Restore session error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      isLoading.value = true;

      // Jangan biarkan profil akun lama dipakai ketika login gagal.
      currentUser.value = null;

      final user = await _authRepository.signIn(
        email: email.trim(),
        password: password,
      );

      if (user == null) {
        throw Exception('Data profil pengguna tidak ditemukan.');
      }

      currentUser.value = user;
      _runPostAuthTasks(user);

      Get.snackbar(
        'Berhasil',
        'Login berhasil.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      currentUser.value = null;

      Get.snackbar(
        'Login gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<UserModel?> signInWithGoogle({
    String role = 'buyer',
    bool activateRole = false,
  }) async {
    try {
      isLoading.value = true;
      currentUser.value = null;

      final user = await _authRepository.signInWithGoogle(
        role: role,
        activateRole: activateRole,
      );

      if (user == null) {
        throw Exception('Data profil pengguna tidak ditemukan.');
      }

      currentUser.value = user;
      _runPostAuthTasks(user);

      Get.snackbar(
        'Berhasil',
        'Autentikasi Google berhasil.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.heritageBrown,
        colorText: AppColors.softWhite,
      );

      return user;
    } catch (e) {
      currentUser.value = null;

      Get.snackbar(
        'Login gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );

      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      isLoading.value = true;

      final user = await _authRepository.signUp(
        name: name.trim(),
        email: email.trim(),
        password: password,
        role: role,
      );

      if (user == null) {
        throw Exception('Registrasi gagal.');
      }

      // Firebase otomatis login setelah akun dibuat.
      // Akhiri sesi agar pengguna harus login manual.
      await _authRepository.signOut();

      currentUser.value = null;

      Get.snackbar(
        'Registrasi berhasil',
        'Silakan login menggunakan akun yang baru dibuat.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      currentUser.value = null;

      Get.snackbar(
        'Registrasi gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      isLoading.value = true;

      final user = currentUser.value;

      try {
        await _cartSyncService.stopListening();
      } catch (e) {
        debugPrint('Stop cart sync error: $e');
      }

      if (user != null) {
        await _removeCurrentDevice(user);
      }

      await _authRepository.signOut();

      currentUser.value = null;

      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Get.snackbar(
        'Logout gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      isLoading.value = true;

      await _authRepository.resetPassword(email.trim());

      Get.snackbar(
        'Berhasil',
        'Link reset password telah dikirim ke email.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Gagal', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _installationIdSubscription?.cancel();
    super.onClose();
  }
}
