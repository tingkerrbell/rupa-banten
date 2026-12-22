import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../data/models/store_model.dart';
import '../../data/providers/local/connectivity_plus.dart';
import '../../data/repositories/store_repository.dart';
import '../views/seller/utils/store_form_validator.dart';
import '../views/seller/utils/store_location_helper.dart';
import '../views/seller/utils/store_location_service.dart';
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
class SellerStoreFormController extends GetxController {
  SellerStoreFormController({
    StoreRepository? storeRepository,
    String? Function()? currentUidResolver,
    Future<bool> Function()? connectivityChecker,
    DateTime Function()? clock,
    StoreLocationService? locationService,
  }) : _storeRepository = storeRepository ?? Get.find<StoreRepository>(),
       _currentUidResolver = currentUidResolver ?? _defaultUidResolver,
       _connectivityChecker =
           connectivityChecker ?? _defaultConnectivityChecker,
       _clock = clock ?? DateTime.now,
       _locationService = locationService ?? const StoreLocationService();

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
  final StoreLocationService _locationService;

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
  final RxBool isLocating = false.obs;
  final Rxn<double> latitude = Rxn<double>();
  final Rxn<double> longitude = Rxn<double>();
  final RxnString locationLabel = RxnString();
  final RxnString locationError = RxnString();

  /// Toko yang tersimpan saat ini (null = mode buat).
  StoreModel? _original;
  String? _uid;
  String? _originalBaseAddress;
  String? _originalLocationLabel;
  double? _originalLatitude;
  double? _originalLongitude;

  bool _isLoading = false;
  bool _isSubmitting = false;

  String get title => isEditMode.value ? 'Kelola Toko' : 'Buat Toko';
  String get submitLabel => isEditMode.value ? 'Simpan Perubahan' : 'Buat Toko';

  /// True bila isi form berbeda dari data tersimpan (atau, pada mode buat,
  /// bila ada isian). Dipakai untuk konfirmasi saat keluar.
  bool get hasLocation =>
      (locationLabel.value != null && locationLabel.value!.isNotEmpty) ||
      (latitude.value != null && longitude.value != null);

  bool get hasUnsavedChanges {
    final name = StoreFormValidator.normalizeSingleLine(nameController.text);
    final baseAddress = StoreFormValidator.normalizeSingleLine(
      addressController.text,
    );
    final description = StoreFormValidator.normalizeDescription(
      descriptionController.text,
    );

    final original = _original;
    if (original == null) {
      return name.isNotEmpty ||
          baseAddress.isNotEmpty ||
          description != null ||
          hasLocation;
    }

    final originalBase =
        _originalBaseAddress ??
        StoreFormValidator.normalizeSingleLine(original.address);

    return name != StoreFormValidator.normalizeSingleLine(original.name) ||
        baseAddress != originalBase ||
        description !=
            StoreFormValidator.normalizeDescription(original.description) ||
        !_sameLocation();
  }

  bool _sameLocation() {
    final currentLabel = locationLabel.value;
    final currentLat = latitude.value;
    final currentLng = longitude.value;

    if (currentLabel != _originalLocationLabel) return false;

    if ((currentLat == null) != (_originalLatitude == null)) return false;
    if ((currentLng == null) != (_originalLongitude == null)) return false;

    if (currentLat != null && _originalLatitude != null) {
      if (StoreLocationHelper.formatCoord(currentLat) !=
          StoreLocationHelper.formatCoord(_originalLatitude!)) {
        return false;
      }
    }
    if (currentLng != null && _originalLongitude != null) {
      if (StoreLocationHelper.formatCoord(currentLng) !=
          StoreLocationHelper.formatCoord(_originalLongitude!)) {
        return false;
      }
    }

    return true;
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
    final parsed = StoreLocationHelper.parse(store.address);

    nameController.text = store.name;
    addressController.text = parsed.baseAddress;
    descriptionController.text = store.description ?? '';

    _originalBaseAddress = StoreFormValidator.normalizeSingleLine(
      parsed.baseAddress,
    );
    _originalLocationLabel = parsed.label;
    _originalLatitude = parsed.latitude;
    _originalLongitude = parsed.longitude;

    locationLabel.value = parsed.label;
    latitude.value = parsed.latitude;
    longitude.value = parsed.longitude;
    locationError.value = null;
  }

  // Perubahan input

  void onNameChanged(String _) {
    nameError.value = null;
    saveError.value = null;
  }

  void onAddressChanged(String value) {
    addressError.value = null;
    saveError.value = null;
    locationError.value = null;

    // Koordinat lama tidak boleh dipakai jika alamat berubah.
    latitude.value = null;
    longitude.value = null;
    locationLabel.value = null;
  }

  void onDescriptionChanged(String _) {
    descriptionError.value = null;
    saveError.value = null;
  }

  Future<void> pickLocation() async {
    if (isSaving.value || isLocating.value) return;

    locationError.value = null;
    isLocating.value = true;

    try {
      final result = await _locationService.getCurrentLocation();
      if (isClosed) return;

      final address = await _locationService.getAddressFromCoordinates(
        result.latitude,
        result.longitude,
      );
      if (isClosed) return;

      latitude.value = result.latitude;
      longitude.value = result.longitude;
      locationLabel.value = null;

      // Isi otomatis alamat berdasarkan koordinat GPS.
      addressController.text = address;
      addressError.value = null;
      saveError.value = null;
    } on StoreLocationException catch (e) {
      if (!isClosed) locationError.value = e.message;
    } finally {
      if (!isClosed) isLocating.value = false;
    }
  }

  void onLocationLabelChanged(String? value) {
    locationLabel.value = value;
    locationError.value = null;
    saveError.value = null;
  }

  void clearLocation() {
    latitude.value = null;
    longitude.value = null;
    locationLabel.value = null;
    locationError.value = null;
    saveError.value = null;
  }

  // Menyimpan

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
      final baseAddress = StoreFormValidator.normalizeSingleLine(
        addressController.text,
      );
      // Kalau seller mengisi alamat manual, cari koordinat otomatis.
      if (latitude.value == null || longitude.value == null) {
        try {
          final result = await _locationService.getCoordinatesFromAddress(
            baseAddress,
          );

          if (isClosed) return StoreSaveResult.failed;

          latitude.value = result.latitude;
          longitude.value = result.longitude;
          locationLabel.value = null;
        } on StoreLocationException catch (e) {
          locationError.value = e.message;
          return StoreSaveResult.invalid;
        }
      }
      final address = StoreLocationHelper.composeAddress(
        baseAddress: baseAddress,
        label: locationLabel.value,
        latitude: latitude.value,
        longitude: longitude.value,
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
        _originalBaseAddress = baseAddress;
        _originalLocationLabel = locationLabel.value;
        _originalLatitude = latitude.value;
        _originalLongitude = longitude.value;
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
      _originalBaseAddress = baseAddress;
      _originalLocationLabel = locationLabel.value;
      _originalLatitude = latitude.value;
      _originalLongitude = longitude.value;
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

    final lat = latitude.value;
    final lng = longitude.value;
    final label = locationLabel.value;

    locationError.value = null;

    if (addressError.value == null && lat != null && lng != null) {
      final base = StoreFormValidator.normalizeSingleLine(
        addressController.text,
      );
      final composed = StoreLocationHelper.composeAddress(
        baseAddress: base,
        label: label,
        latitude: lat,
        longitude: lng,
      );
      if (composed.runes.length > StoreFormValidator.addressMaxLength) {
        addressError.value =
            'Alamat dan lokasi melebihi ${StoreFormValidator.addressMaxLength} '
            'karakter. Persingkat alamat.';
      }
    }

    return nameError.value == null &&
        addressError.value == null &&
        descriptionError.value == null &&
        locationError.value == null;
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
