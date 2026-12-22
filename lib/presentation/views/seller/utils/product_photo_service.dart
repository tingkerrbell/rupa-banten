import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../../../../core/services/supabase_storage_service.dart';

/// Sumber foto produk.
enum PhotoSource { camera, gallery }

/// Foto yang dipilih seller (belum diunggah).
class PickedProductPhoto {
  const PickedProductPhoto({
    required this.path,
    required this.extension,
    required this.sizeBytes,
  });

  /// Path file lokal (cache aplikasi).
  final String path;

  /// 'jpg', 'png', atau 'webp'.
  final String extension;
  final int sizeBytes;
}

/// Foto yang sudah ada di Supabase Storage.
class UploadedProductPhoto {
  const UploadedProductPhoto({required this.url, required this.path});

  /// URL publik untuk ProductModel.imageUrls.
  final String url;

  /// Path objek di bucket: {sellerUid}/{productId}/{file}.
  final String path;
}

/// Kesalahan foto dengan pesan Indonesia siap tampil.
class ProductPhotoException implements Exception {
  const ProductPhotoException(this.message);

  final String message;

  @override
  String toString() => 'ProductPhotoException: $message';
}

/// Pembungkus foto produk di atas [SupabaseStorageService] yang sudah ada
/// (tidak membuat klien Supabase baru).
class ProductPhotoService {
  ProductPhotoService({SupabaseStorageService? storage, ImagePicker? picker})
    : _storage = storage,
      _picker = picker ?? ImagePicker();

  static const String bucket = 'product-images';
  static const int maxBytes = 3 * 1024 * 1024;
  static const double maxDimension = 1280;
  static const int imageQuality = 80;

  static const String unsupportedMessage =
      'Unggah foto hanya tersedia di aplikasi Android.';
  static const String cameraFailedMessage =
      'Kamera tidak dapat dibuka. Periksa izin kamera di pengaturan.';
  static const String galleryFailedMessage =
      'Galeri tidak dapat dibuka. Periksa izin akses foto di pengaturan.';
  static const String invalidFormatMessage =
      'Format foto tidak didukung. Gunakan JPG, PNG, atau WebP.';
  static const String tooLargeMessage =
      'Ukuran foto terlalu besar. Pilih foto yang lebih kecil.';
  static const String unreadableMessage =
      'Foto tidak dapat dibaca. Pilih foto lain.';
  static const String uploadFailedMessage =
      'Gagal mengunggah foto. Periksa koneksi lalu coba lagi.';

  final SupabaseStorageService? _storage;
  final ImagePicker _picker;

  /// Unggah memakai dart:io File, sehingga tidak tersedia di Web.
  bool get isSupported => !kIsWeb;

  SupabaseStorageService get _service =>
      _storage ?? Get.find<SupabaseStorageService>();

  // Memilih foto

  /// Mengembalikan null bila seller membatalkan pemilihan.
  Future<PickedProductPhoto?> pickPhoto(PhotoSource source) async {
    if (!isSupported) throw const ProductPhotoException(unsupportedMessage);

    final XFile? file;

    try {
      file = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: maxDimension,
        maxHeight: maxDimension,
        imageQuality: imageQuality,
      );
    } on PlatformException catch (e) {
      debugPrint('Product photo: gagal membuka picker: $e');
      throw ProductPhotoException(
        source == PhotoSource.camera
            ? cameraFailedMessage
            : galleryFailedMessage,
      );
    }

    if (file == null) return null;

    return _validate(file);
  }

  Future<PickedProductPhoto> _validate(XFile file) async {
    final extension = _extensionOf(file);
    if (extension == null) {
      throw const ProductPhotoException(invalidFormatMessage);
    }

    final int size;
    try {
      size = await file.length();
    } catch (e) {
      debugPrint('Product photo: gagal membaca ukuran: $e');
      throw const ProductPhotoException(unreadableMessage);
    }

    if (size <= 0) throw const ProductPhotoException(unreadableMessage);
    if (size > maxBytes) throw const ProductPhotoException(tooLargeMessage);

    return PickedProductPhoto(
      path: file.path,
      extension: extension,
      sizeBytes: size,
    );
  }

  /// Ekstensi dari path/nama file, atau dari tipe MIME bila tidak ada.
  /// Null bila bukan JPG/PNG/WebP.
  static String? _extensionOf(XFile file) {
    var ext = p.extension(file.path).replaceFirst('.', '').toLowerCase();

    if (ext.isEmpty)
      ext = p.extension(file.name).replaceFirst('.', '').toLowerCase();

    if (ext.isEmpty) {
      ext = switch (file.mimeType) {
        'image/jpeg' => 'jpg',
        'image/png' => 'png',
        'image/webp' => 'webp',
        _ => '',
      };
    }

    if (ext == 'jpeg') ext = 'jpg';

    return const ['jpg', 'png', 'webp'].contains(ext) ? ext : null;
  }

  // Unggah dan hapus

  /// Path objek: {sellerUid}/{productId}/{epochMicros}_{acak}.{ext}
  static String buildStoragePath({
    required String sellerUid,
    required String productId,
    required String extension,
    DateTime? now,
    Random? random,
  }) {
    final time = (now ?? DateTime.now()).microsecondsSinceEpoch.toRadixString(
      36,
    );
    final salt = (random ?? Random.secure())
        .nextInt(0x7fffffff)
        .toRadixString(36);

    return '$sellerUid/$productId/${time}_$salt.$extension';
  }

  Future<UploadedProductPhoto> uploadProductPhoto({
    required String sellerUid,
    required String productId,
    required PickedProductPhoto photo,
  }) async {
    if (!isSupported) throw const ProductPhotoException(unsupportedMessage);

    if (sellerUid.isEmpty ||
        productId.isEmpty ||
        sellerUid.contains('/') ||
        productId.contains('/')) {
      throw const ProductPhotoException(uploadFailedMessage);
    }

    final path = buildStoragePath(
      sellerUid: sellerUid,
      productId: productId,
      extension: photo.extension,
    );

    try {
      final url = await _service.uploadFile(
        bucket: bucket,
        filePath: photo.path,
        storagePath: path,
      );

      return UploadedProductPhoto(url: url, path: path);
    } catch (e) {
      debugPrint('Product photo: unggah gagal: $e');
      throw const ProductPhotoException(uploadFailedMessage);
    }
  }

  /// Menghapus objek berdasarkan path. Tidak pernah melempar error; false
  /// bila gagal (file yatim ditoleransi).
  Future<bool> deletePath(String storagePath) async {
    try {
      await _service.deleteFile(bucket: bucket, storagePath: storagePath);
      return true;
    } catch (e) {
      debugPrint('Product photo: hapus gagal ($storagePath): $e');
      return false;
    }
  }

  /// Menghapus file dari URL publiknya, hanya bila file itu ada di bucket
  Future<bool> deleteByUrl(String url, {required String ownerUid}) async {
    final path = storagePathFromUrl(url);

    if (path == null || ownerUid.isEmpty) return false;
    if (!path.startsWith('$ownerUid/')) return false;

    return deletePath(path);
  }

  /// Mengambil path objek dari URL publik Supabase
  static String? storagePathFromUrl(String url) {
    const marker = '/object/public/$bucket/';

    final index = url.indexOf(marker);
    if (index == -1) return null;

    var rest = url.substring(index + marker.length);

    final query = rest.indexOf('?');
    if (query != -1) rest = rest.substring(0, query);

    if (rest.isEmpty) return null;

    try {
      return Uri.decodeComponent(rest);
    } catch (_) {
      return null;
    }
  }
}
