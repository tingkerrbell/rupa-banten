import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../data/models/store_model.dart';
import '../../data/providers/local/connectivity_plus.dart';
import '../../data/repositories/store_repository.dart';
import '../views/seller/utils/store_form_validator.dart';
import 'auth_controller.dart';

/// Kondisi pemuatan awal form toko.
enum StoreFormStatus { loading, ready, error }

/// Hasil percobaan menyimpan.
enum StoreSaveResult {
  /// Tersimpan (dibuat atau diperbarui).
  success,

  /// Mode edit tanpa perubahan; tidak ada penulisan.
  unchanged,

  /// Validasi form gagal; pesan ada di field error.
  invalid,

  /// Perangkat offline; pesan ada di [SellerStoreFormController.saveError].
  offline,

  /// Gagal menyimpan; pesan ada di [SellerStoreFormController.saveError].
  failed,
}

/// Controller form buat/kelola toko (seller), tahap 1: tanpa gambar.
///
/// Hanya memakai [StoreRepository]; tidak memanggil Firestore/Supabase
/// secara langsung. ID toko = UID seller (satu toko per seller).
class SellerStoreFormController extends GetxController {
  SellerStoreFormController({
    StoreRepository? storeRepository,
    String? Function()? currentUidResolver,
    Future<bool> Function()? connectivityChecker,
    DateTime Function()? clock,
  }) : _storeRepository = storeRepository ?? Get.find<StoreRepository>(),
       _currentUidResolver = currentUidResolver ?? _defaultUidResolver,
       _connectivityChecker =
           connectivityChecker ?? _defaultConnectivityChecker,
       _clock = clock ?? DateTime.now;

  static const Duration saveTimeout = Duration(seconds: 20);

  static const String offlineMessage =
      'Anda sedang offline. Perubahan tidak dapat disimpan.';
  static const String saveFailedMessage =
      'Gagal menyimpan toko. Periksa koneksi lalu coba lagi.';
  static const String saveTimeoutMessage =
      'Koneksi lambat. Perubahan mungkin belum tersimpan. '
      'Periksa koneksi lalu coba lagi.';
  static const String conflictMessage =
      'Toko sudah tersimpan sebelumnya. Periksa data, lalu simpan lagi '
      'bila perlu.';

  final StoreRepository _storeRepository;
  final String? Function() _currentUidResolver;
  final Future<bool> Function() _connectivityChecker;
  final DateTime Function() _clock;

  static String? _defaultUidResolver() {
    return Get.find<AuthController>().currentUser.value?.uid;
  }

  static Future<bool> _defaultConnectivityChecker() {
    return Get.find<ConnectivityProvider>().isConnected;
  }

  // Input.
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // State layar.
  final Rx<StoreFormStatus> status = StoreFormStatus.loading.obs;
  final RxString loadError = ''.obs;
  final RxBool isEditMode = false.obs;
  final RxBool isSaving = false.obs;

  // Pesan error.
  final RxnString nameError = RxnString();
  final RxnString addressError = RxnString();
  final RxnString descriptionError = RxnString();
  final RxnString saveError = RxnString();

  /// Toko yang tersimpan saat ini (null = mode buat).
  StoreModel? _original;
  String? _uid;

  bool _isLoading = false;
  bool _isSubmitting = false;

  String get title => isEditMode.value ? 'Kelola Toko' : 'Buat Toko';
  String get submitLabel => isEditMode.value ? 'Simpan Perubahan' : 'Buat Toko';

  /// True bila isi form berbeda dari data tersimpan (atau, pada mode buat,
  /// bila ada isian). Dipakai untuk konfirmasi saat keluar.
  bool get hasUnsavedChanges {
    final name = StoreFormValidator.normalizeSingleLine(nameController.text);
    final address = StoreFormValidator.normalizeSingleLine(
      addressController.text,
    );
    final description = StoreFormValidator.normalizeDescription(
      descriptionController.text,
    );

    final original = _original;
    if (original == null) {
      return name.isNotEmpty || address.isNotEmpty || description != null;
    }

    return name != StoreFormValidator.normalizeSingleLine(original.name) ||
        address != StoreFormValidator.normalizeSingleLine(original.address) ||
        description !=
            StoreFormValidator.normalizeDescription(original.description);
  }

  @override
  void onReady() {
    super.onReady();
    unawaited(loadStore());
  }

  @override
  void onClose() {
    nameController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  // -------------------------------------------------------------------------
  // Memuat
  // -------------------------------------------------------------------------

  Future<void> loadStore() async {
    if (_isLoading) return;
    _isLoading = true;

    status.value = StoreFormStatus.loading;
    loadError.value = '';

    try {
      final uid = _currentUidResolver();

      if (uid == null || uid.isEmpty) {
        _failLoad('Sesi akun tidak ditemukan. Silakan login ulang.');
        return;
      }
      _uid = uid;

      final existing = await _storeRepository.getStoreByOwnerId(uid);
      if (isClosed) return;

      _original = existing;
      isEditMode.value = existing != null;

      if (existing != null) {
        _fillForm(existing);
      }

      status.value = StoreFormStatus.ready;
    } catch (e) {
      debugPrint('Seller store form: gagal memuat toko: $e');
      if (!isClosed) {
        _failLoad('Gagal memuat data toko. Periksa koneksi lalu coba lagi.');
      }
    } finally {
      _isLoading = false;
    }
  }

  void _failLoad(String message) {
    loadError.value = message;
    status.value = StoreFormStatus.error;
  }

  void _fillForm(StoreModel store) {
    nameController.text = store.name;
    addressController.text = store.address;
    descriptionController.text = store.description ?? '';
  }

  // -------------------------------------------------------------------------
  // Perubahan input
  // -------------------------------------------------------------------------

  void onNameChanged(String _) {
    nameError.value = null;
    saveError.value = null;
  }

  void onAddressChanged(String _) {
    addressError.value = null;
    saveError.value = null;
  }

  void onDescriptionChanged(String _) {
    descriptionError.value = null;
    saveError.value = null;
  }

  // -------------------------------------------------------------------------
  // Menyimpan
  // -------------------------------------------------------------------------

  Future<StoreSaveResult> submit() async {
    if (_isSubmitting || status.value != StoreFormStatus.ready) {
      return StoreSaveResult.failed;
    }

    _isSubmitting = true;
    isSaving.value = true;
    saveError.value = null;

    try {
      if (!_validateAll()) return StoreSaveResult.invalid;

      if (!await _isOnline()) {
        saveError.value = offlineMessage;
        return StoreSaveResult.offline;
      }

      final uid = _uid;
      if (uid == null || uid.isEmpty) {
        saveError.value = 'Sesi akun tidak ditemukan. Silakan login ulang.';
        return StoreSaveResult.failed;
      }

      final name = StoreFormValidator.normalizeSingleLine(nameController.text);
      final address = StoreFormValidator.normalizeSingleLine(
        addressController.text,
      );
      final description = StoreFormValidator.normalizeDescription(
        descriptionController.text,
      );
      final now = _clock();

      final original = _original;

      if (original == null) {
        // Mode buat. createStore memakai set (menimpa), jadi periksa dulu
        // agar toko yang sudah ada tidak tertimpa.
        final existing = await _storeRepository.getStoreByOwnerId(uid);

        if (existing != null) {
          _original = existing;
          isEditMode.value = true;
          saveError.value = conflictMessage;
          return StoreSaveResult.failed;
        }

        final store = StoreModel(
          id: uid,
          ownerId: uid,
          name: name,
          description: description,
          address: address,
          isActive: true,
          createdAt: now,
          updatedAt: now,
        );

        await _storeRepository.createStore(store).timeout(saveTimeout);

        _original = store;
        isEditMode.value = true;
        return StoreSaveResult.success;
      }

      // Mode edit.
      if (!hasUnsavedChanges) return StoreSaveResult.unchanged;

      // updateStore menimpa seluruh dokumen: semua nilai lama dibawa.
      final updated = StoreModel(
        id: original.id,
        ownerId: original.ownerId,
        name: name,
        description: description,
        address: address,
        imageUrl: original.imageUrl,
        isActive: original.isActive,
        createdAt: original.createdAt,
        updatedAt: now,
      );

      await _storeRepository.updateStore(updated).timeout(saveTimeout);

      _original = updated;
      return StoreSaveResult.success;
    } on TimeoutException catch (e) {
      debugPrint('Seller store form: simpan timeout: $e');
      saveError.value = saveTimeoutMessage;
      return StoreSaveResult.failed;
    } catch (e) {
      debugPrint('Seller store form: gagal menyimpan toko: $e');
      saveError.value = saveFailedMessage;
      return StoreSaveResult.failed;
    } finally {
      _isSubmitting = false;
      if (!isClosed) {
        isSaving.value = false;
      }
    }
  }

  bool _validateAll() {
    nameError.value = StoreFormValidator.validateName(nameController.text);
    addressError.value = StoreFormValidator.validateAddress(
      addressController.text,
    );
    descriptionError.value = StoreFormValidator.validateDescription(
      descriptionController.text,
    );

    return nameError.value == null &&
        addressError.value == null &&
        descriptionError.value == null;
  }

  /// Jika koneksi tidak bisa ditentukan, biarkan penulisan dicoba.
  Future<bool> _isOnline() async {
    try {
      return await _connectivityChecker();
    } catch (e) {
      debugPrint('Seller store form: cek koneksi gagal: $e');
      return true;
    }
  }
}
