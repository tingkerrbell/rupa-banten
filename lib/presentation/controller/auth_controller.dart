
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
    // Listen for FID changes.
    _installationIdSubscription =
        _notificationService.installationIdChanges.listen((id) {
      final user = currentUser.value;

      if (id != null && user != null) {
        unawaited(_saveDevice(user, id));
      }
    });

    // Handle FID that arrived before login.
    final id = _notificationService.installationId;
    final user = currentUser.value;

    if (id != null && user != null) {
      unawaited(_saveDevice(user, id));
    }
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

      await _deviceRepository.removeDevice(
        uid: user.uid,
        installationId: id,
      );

      debugPrint('Device unregistered for user: ${user.uid}');
    } catch (e) {
      // Device cleanup failure should not block logout.
      debugPrint('Remove device error: $e');
    }
  }

  Future<void> restoreSession() async {
    try {
      isLoading.value = true;

      final user = await _authRepository.getCurrentUser();
      currentUser.value = user;

      if (user != null) {
        final id = _notificationService.installationId;

        if (id != null) {
          await _saveDevice(user, id);
        }

        if (user.roles.contains('buyer')) {
          _cartSyncService.startListening(user.uid);
          await _cartSyncService.syncCart(user.uid);
        }
      }
    } catch (e) {
      currentUser.value = null;
      debugPrint('Restore session error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      final user = await _authRepository.signIn(
        email: email.trim(),
        password: password,
      );

      if (user == null) {
        throw Exception('Data pengguna tidak ditemukan.');
      }

      currentUser.value = user;

      final id = _notificationService.installationId;

      if (id != null) {
        await _saveDevice(user, id);
      }

      if (user.roles.contains('buyer')) {
        _cartSyncService.startListening(user.uid);
        await _cartSyncService.syncCart(user.uid);
      }

      Get.snackbar(
        'Berhasil',
        'Login berhasil.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Login gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      final user = await _authRepository.signUp(
        name: name.trim(),
        email: email.trim(),
        password: password,
      );

      if (user == null) {
        throw Exception('Registrasi gagal.');
      }

      currentUser.value = user;

      final id = _notificationService.installationId;

      if (id != null) {
        await _saveDevice(user, id);
      }

      if (user.roles.contains('buyer')) {
        _cartSyncService.startListening(user.uid);
        await _cartSyncService.syncCart(user.uid);
      }

      Get.snackbar(
        'Berhasil',
        'Akun berhasil dibuat.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Registrasi gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signOut() async {
    try {
      isLoading.value = true;

      final user = currentUser.value;

      if (user != null) {
        await _removeCurrentDevice(user);
      }

      await _cartSyncService.stopListening();
      await _authRepository.signOut();

      currentUser.value = null;

      Get.snackbar(
        'Berhasil',
        'Kamu berhasil logout.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Logout gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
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
      Get.snackbar(
        'Gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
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
