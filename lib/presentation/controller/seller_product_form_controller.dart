import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../data/models/product_model.dart';
import '../../data/models/store_model.dart';
import '../../data/providers/local/connectivity_plus.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/store_repository.dart';
import '../views/seller/utils/product_form_validator.dart';
import '../views/seller/utils/product_photo_service.dart';
import 'auth_controller.dart';

/// Kondisi pemuatan awal form produk.
enum ProductFormStatus { loading, ready, error }

/// Hasil percobaan menyimpan.
enum ProductSaveResult {
  /// Tersimpan (dibuat atau diperbarui).
  success,

  /// Mode edit tanpa perubahan; tidak ada penulisan.
  unchanged,

  /// Validasi gagal; pesan ada di field error.
  invalid,

  /// Offline; pesan ada di [SellerProductFormController.saveError].
  offline,

  /// Gagal menyimpan; pesan ada di [SellerProductFormController.saveError].
  failed,
}

/// Controller form tambah/edit produk (seller), tanpa foto.
class SellerProductFormController extends GetxController {
  SellerProductFormController({
    ProductRepository? productRepository,
    StoreRepository? storeRepository,
    String? productId,
    String? Function()? currentUidResolver,
    Future<bool> Function()? connectivityChecker,
    DateTime Function()? clock,
    String Function()? idGenerator,
    ProductPhotoService? photoService
  }) : _productRepository = productRepository ?? Get.find<ProductRepository>(),
       _storeRepository = storeRepository ?? Get.find<StoreRepository>(),
       _productId = productId ?? _argumentProductId(),
       _currentUidResolver = currentUidResolver ?? _defaultUidResolver,
       _connectivityChecker =
           connectivityChecker ?? _defaultConnectivityChecker,
       _clock = clock ?? DateTime.now,
       _photoService = photoService ?? ProductPhotoService(),
       _idGenerator = idGenerator ?? _defaultIdGenerator;

  static const Duration saveTimeout = Duration(seconds: 20);

  static const String offlineMessage =
      'Anda sedang offline. Perubahan tidak dapat disimpan.';
  static const String saveFailedMessage =
      'Gagal menyimpan produk. Periksa koneksi lalu coba lagi.';
  static const String saveTimeoutMessage =
      'Koneksi lambat. Perubahan mungkin belum tersimpan. '
      'Periksa koneksi lalu coba lagi.';
  static const String notFoundMessage =
      'Produk tidak ditemukan. Mungkin sudah dihapus.';
  static const String noAccessMessage =
      'Anda tidak memiliki akses ke produk ini.';
  static const String noStoreMessage =
      'Anda belum memiliki toko. Buat toko lebih dulu di menu Kelola Toko.';
  static const String sessionMessage =
      'Sesi akun tidak ditemukan. Silakan login ulang.';

  final ProductRepository _productRepository;
  final StoreRepository _storeRepository;
  final String? _productId;
  final String? Function() _currentUidResolver;
  final Future<bool> Function() _connectivityChecker;
  final DateTime Function() _clock;
  final String Function() _idGenerator;
  final ProductPhotoService _photoService;

  static const Duration uploadTimeout = Duration(seconds: 60);

  static String? _argumentProductId() {
    final args = Get.arguments;
    return (args is String && args.isNotEmpty) ? args : null;
  }

  static String? _defaultUidResolver() {
    return Get.find<AuthController>().currentUser.value?.uid;
  }

  static Future<bool> _defaultConnectivityChecker() {
    return Get.find<ConnectivityProvider>().isConnected;
  }

  static String _defaultIdGenerator() {
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final salt = Random.secure().nextInt(0x7fffffff).toRadixString(36);
    return 'prd_$time$salt';
  }

  // Input.
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final RxnString category = RxnString();
  final RxBool isActive = true.obs;
  // Foto produk.
  final Rxn<PickedProductPhoto> pickedPhoto = Rxn<PickedProductPhoto>();
  final RxBool removePhoto = false.obs;
  final RxBool isUploadingPhoto = false.obs;
  final RxnString photoError = RxnString();

  // State layar.
  final Rx<ProductFormStatus> status = ProductFormStatus.loading.obs;
  final RxString loadError = ''.obs;
  final RxBool isEditMode = false.obs;
  final RxBool isSaving = false.obs;

  // Pesan error.
  final RxnString nameError = RxnString();
  final RxnString priceError = RxnString();
  final RxnString stockError = RxnString();
  final RxnString categoryError = RxnString();
  final RxnString descriptionError = RxnString();
  final RxnString saveError = RxnString();

  ProductModel? _original;
  StoreModel? _store;
  String? _uid;

  /// ID produk baru; dibuat sekali agar simpan ulang tidak membuat ganda.
  String? _newProductId;

  /// Stok saat form dimuat, untuk mendeteksi apakah seller mengubahnya.
  int? _loadedStock;

  bool _isLoading = false;
  bool _isSubmitting = false;

  String get title => isEditMode.value ? 'Edit Produk' : 'Tambah Produk';
  String get submitLabel => isEditMode.value ? 'Simpan Perubahan' : 'Tambah Produk';

  /// Pilihan kategori. Kategori lama di luar daftar tetap muncul agar produk
  /// lama bisa diedit tanpa dipaksa mengganti kategori.
  List<String> get categoryOptions {
    final current = _original?.categoryId;

    if (current != null &&
        current.isNotEmpty &&
        !ProductCategories.all.contains(current)) {
      return [...ProductCategories.all, current];
    }

    return ProductCategories.all;
  }

  /// Unggah foto tidak tersedia di Web.
  bool get photoSupported => _photoService.isSupported;

  /// Foto tersimpan saat ini (slot pertama imageUrls), atau null.
  String? get currentPhotoUrl {
    final urls = _original?.imageUrls;
    return (urls == null || urls.isEmpty) ? null : urls.first;
  }

  Future<void> pickPhoto(PhotoSource source) async {
    if (isSaving.value) return;
    photoError.value = null;

    try {
      final photo = await _photoService.pickPhoto(source);
      if (photo == null) return; // Dibatalkan: tidak ada perubahan.

      pickedPhoto.value = photo;
      removePhoto.value = false;
      saveError.value = null;
    } on ProductPhotoException catch (e) {
      photoError.value = e.message;
    }
  }

  /// Membatalkan pilihan foto baru (belum diunggah).
  void clearPickedPhoto() {
    pickedPhoto.value = null;
    photoError.value = null;
  }

  /// Menandai foto tersimpan untuk dihapus saat produk disimpan.
  void removeCurrentPhoto() {
    pickedPhoto.value = null;
    removePhoto.value = true;
    photoError.value = null;
  }

  void undoRemovePhoto() {
    removePhoto.value = false;
  }

  /// True bila isi form berbeda dari data tersimpan (atau, pada mode buat,
  /// bila ada isian). Dipakai untuk konfirmasi saat keluar.
  bool get hasUnsavedChanges {
    if (pickedPhoto.value != null || removePhoto.value) return true;
    final name = ProductFormValidator.normalizeName(nameController.text);
    final description = ProductFormValidator.normalizeDescription(
      descriptionController.text,
    );
    final original = _original;

    if (original == null) {
      return name.isNotEmpty ||
          description.isNotEmpty ||
          priceController.text.trim().isNotEmpty ||
          stockController.text.trim().isNotEmpty ||
          category.value != null ||
          !isActive.value;
    }

    final price = ProductFormValidator.parsePrice(priceController.text);
    final stock = ProductFormValidator.parseStock(stockController.text);

    return name != ProductFormValidator.normalizeName(original.name) ||
        description !=
            ProductFormValidator.normalizeDescription(original.description) ||
        price == null ||
        price != original.price ||
        stock == null ||
        stock != original.stock ||
        category.value != original.categoryId ||
        isActive.value != original.isActive;
  }

  @override
  void onReady() {
    super.onReady();
    unawaited(loadForm());
  }

  @override
  void onClose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  // Memuat
 
  Future<void> loadForm() async {
    if (_isLoading) return;
    _isLoading = true;

    status.value = ProductFormStatus.loading;
    loadError.value = '';

    try {
      final uid = _currentUidResolver();

      if (uid == null || uid.isEmpty) {
        _failLoad(sessionMessage);
        return;
      }
      _uid = uid;

      // Produk wajib terhubung ke toko; tanpa toko, form tidak bisa dipakai.
      final store = await _storeRepository.getStoreByOwnerId(uid);
      if (isClosed) return;

      if (store == null) {
        _failLoad(noStoreMessage);
        return;
      }
      _store = store;

      final productId = _productId;

      if (productId != null) {
        final product = await _productRepository.getProductById(productId);
        if (isClosed) return;

        if (product == null) {
          _failLoad(notFoundMessage);
          return;
        }
        if (product.sellerId != uid) {
          _failLoad(noAccessMessage);
          return;
        }

        _original = product;
        _loadedStock = product.stock;
        isEditMode.value = true;
        _fillForm(product);
      }

      status.value = ProductFormStatus.ready;
    } catch (e) {
      debugPrint('Seller product form: gagal memuat: $e');
      if (!isClosed) {
        _failLoad('Gagal memuat data. Periksa koneksi lalu coba lagi.');
      }
    } finally {
      _isLoading = false;
    }
  }

  void _failLoad(String message) {
    loadError.value = message;
    status.value = ProductFormStatus.error;
  }

  void _fillForm(ProductModel product) {
    nameController.text = product.name;
    descriptionController.text = product.description;
    priceController.text = product.price.round().toString();
    stockController.text = product.stock.toString();
    category.value = product.categoryId;
    isActive.value = product.isActive;
  }

  // Perubahan input
  
  void onNameChanged(String _) {
    nameError.value = null;
    saveError.value = null;
  }

  void onPriceChanged(String _) {
    priceError.value = null;
    saveError.value = null;
  }

  void onStockChanged(String _) {
    stockError.value = null;
    saveError.value = null;
  }

  void onDescriptionChanged(String _) {
    descriptionError.value = null;
    saveError.value = null;
  }

  void onCategoryChanged(String? value) {
    category.value = value;
    categoryError.value = null;
    saveError.value = null;
  }

  void onActiveChanged(bool value) {
    isActive.value = value;
    saveError.value = null;
  }

  // Menyimpan
  
    Future<ProductSaveResult> submit() async {
    if (_isSubmitting || status.value != ProductFormStatus.ready) {
      return ProductSaveResult.failed;
    }

    _isSubmitting = true;
    isSaving.value = true;
    saveError.value = null;
    photoError.value = null;

    // Foto yang baru diunggah pada percobaan ini. Dihapus di finally bila
    // penulisan Firestore ditolak. Diset null setelah Firestore berhasil,
    // atau saat timeout (penulisan mungkin tetap selesai; file dibiarkan
    // agar tidak ada referensi rusak).
    UploadedProductPhoto? uploaded;

    try {
      if (!_validateAll()) return ProductSaveResult.invalid;

      if (!await _isOnline()) {
        saveError.value = offlineMessage;
        return ProductSaveResult.offline;
      }

      final uid = _uid;
      final store = _store;

      if (uid == null || uid.isEmpty) {
        saveError.value = sessionMessage;
        return ProductSaveResult.failed;
      }
      if (store == null) {
        saveError.value = noStoreMessage;
        return ProductSaveResult.failed;
      }

      final name = ProductFormValidator.normalizeName(nameController.text);
      final description = ProductFormValidator.normalizeDescription(
        descriptionController.text,
      );
      final price = ProductFormValidator.parsePrice(priceController.text)!;
      final inputStock = ProductFormValidator.parseStock(
        stockController.text,
      )!;
      final categoryId = category.value!;
      final now = _clock();
      final original = _original;
      final picked = pickedPhoto.value;

      if (original == null) {
        // Mode buat. ID dibuat sekali; simpan ulang menulis dokumen yang sama.
        final id = _newProductId ??= _idGenerator();

        var imageUrls = const <String>[];

        if (picked != null) {
          final photo = await _uploadPhoto(uid, id, picked);
          uploaded = photo;
          imageUrls = [photo.url];
        }

        final product = ProductModel(
          id: id,
          sellerId: uid,
          storeId: store.id,
          name: name,
          description: description,
          price: price,
          stock: inputStock,
          imageUrls: imageUrls,
          categoryId: categoryId,
          isActive: isActive.value,
          createdAt: now,
          updatedAt: now,
        );

        await _productRepository.createProduct(product).timeout(saveTimeout);

        uploaded = null;
        pickedPhoto.value = null;
        _original = product;
        _loadedStock = product.stock;
        isEditMode.value = true;
        return ProductSaveResult.success;
      }

      // Mode edit.
      if (!hasUnsavedChanges) return ProductSaveResult.unchanged;

      // updateProduct menimpa seluruh dokumen, jadi ambil data terbaru dulu.
      final latest = await _productRepository
          .getProductById(original.id)
          .timeout(saveTimeout);

      if (latest == null) {
        saveError.value = notFoundMessage;
        return ProductSaveResult.failed;
      }
      if (latest.sellerId != uid) {
        saveError.value = noAccessMessage;
        return ProductSaveResult.failed;
      }

      // Stok tidak diubah seller -> pakai stok terbaru (checkout pembeli
      // mungkin sudah menguranginya). Diubah -> pakai nilai input.
      final stock = inputStock == _loadedStock ? latest.stock : inputStock;

      var imageUrls = latest.imageUrls;
      String? oldPhotoUrl;

      if (picked != null) {
        final photo = await _uploadPhoto(uid, latest.id, picked);
        uploaded = photo;
        oldPhotoUrl = latest.imageUrls.isEmpty ? null : latest.imageUrls.first;
        imageUrls = [photo.url, ...latest.imageUrls.skip(1)];
      } else if (removePhoto.value && latest.imageUrls.isNotEmpty) {
        oldPhotoUrl = latest.imageUrls.first;
        imageUrls = latest.imageUrls.skip(1).toList();
      }

      final updated = ProductModel(
        id: latest.id,
        sellerId: latest.sellerId,
        storeId: latest.storeId,
        name: name,
        description: description,
        price: price,
        stock: stock,
        imageUrls: imageUrls,
        categoryId: categoryId,
        isActive: isActive.value,
        createdAt: latest.createdAt,
        updatedAt: now,
      );

      await _productRepository.updateProduct(updated).timeout(saveTimeout);

      // Firestore berhasil: foto baru sah; file lama dibersihkan (best-effort).
      uploaded = null;
      if (oldPhotoUrl != null) {
        unawaited(_photoService.deleteByUrl(oldPhotoUrl, ownerUid: uid));
      }

      pickedPhoto.value = null;
      removePhoto.value = false;
      _original = updated;
      _loadedStock = updated.stock;
      stockController.text = updated.stock.toString();
      return ProductSaveResult.success;
    } on ProductPhotoException catch (e) {
      photoError.value = e.message;
      return ProductSaveResult.failed;
    } on TimeoutException catch (e) {
      debugPrint('Seller product form: simpan timeout: $e');
      uploaded = null;
      saveError.value = saveTimeoutMessage;
      return ProductSaveResult.failed;
    } catch (e) {
      debugPrint('Seller product form: gagal menyimpan: $e');
      saveError.value = saveFailedMessage;
      return ProductSaveResult.failed;
    } finally {
      final orphan = uploaded;
      if (orphan != null) {
        unawaited(_photoService.deletePath(orphan.path));
      }

      _isSubmitting = false;
      if (!isClosed) {
        isSaving.value = false;
      }
    }
  }

  Future<UploadedProductPhoto> _uploadPhoto(
    String uid,
    String productId,
    PickedProductPhoto photo,
  ) async {
    isUploadingPhoto.value = true;

    try {
      return await _photoService
          .uploadProductPhoto(
            sellerUid: uid,
            productId: productId,
            photo: photo,
          )
          .timeout(uploadTimeout);
    } on TimeoutException {
      throw const ProductPhotoException(
        ProductPhotoService.uploadFailedMessage,
      );
    } finally {
      if (!isClosed) isUploadingPhoto.value = false;
    }
  }

  bool _validateAll() {
    nameError.value = ProductFormValidator.validateName(nameController.text);
    priceError.value = ProductFormValidator.validatePrice(priceController.text);
    stockError.value = ProductFormValidator.validateStock(stockController.text);
    categoryError.value = _validateCategory();
    descriptionError.value = ProductFormValidator.validateDescription(
      descriptionController.text,
    );

    return nameError.value == null &&
        priceError.value == null &&
        stockError.value == null &&
        categoryError.value == null &&
        descriptionError.value == null;
  }

  /// Kategori lama yang sama dengan data tersimpan tetap diterima.
  String? _validateCategory() {
    final value = category.value;

    if (value != null && value == _original?.categoryId) return null;

    return ProductFormValidator.validateCategory(value);
  }

  /// Jika koneksi tidak bisa ditentukan, biarkan penulisan dicoba.
  Future<bool> _isOnline() async {
    try {
      return await _connectivityChecker();
    } catch (e) {
      debugPrint('Seller product form: cek koneksi gagal: $e');
      return true;
    }
  }
}