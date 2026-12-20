import 'store_form_validator.dart';

/// Daftar kategori produk
abstract final class ProductCategories {
  const ProductCategories._();

  static const List<String> all = [
    'Kuliner',
    'Minuman',
    'Fashion',
    'Kerajinan',
    'Dekorasi',
    'Lainnya',
  ];

  static bool isValid(String? value) => value != null && all.contains(value);
}

/// Validasi dan normalisasi form produk (seller).
abstract final class ProductFormValidator {
  const ProductFormValidator._();

  static const int nameMinLength = 3;
  static const int nameMaxLength = 80;
  static const int descriptionMaxLength = 1000;
  static const int maxPrice = 100000000;
  static const int maxStock = 100000;

  static final RegExp _hasLetterOrDigit = RegExp(
    r'[\p{L}\p{N}]',
    unicode: true,
  );
  static final RegExp _digitsOnly = RegExp(r'^\d+$');
  static final RegExp _separators = RegExp(r'[\s.]');
  static final RegExp _leadingZeros = RegExp(r'^0+(?=\d)');

  // Normalisasi
  static String normalizeName(String? value) =>
      StoreFormValidator.normalizeSingleLine(value);

  /// ProductModel.description wajib String (bukan null), jadi kosong = ''.
  static String normalizeDescription(String? value) =>
      StoreFormValidator.normalizeMultiLine(value);

  /// Membuang spasi, titik pemisah ribuan, dan nol di depan.
  /// Hasil bisa berupa teks non-angka (akan ditolak oleh validasi).
  static String _cleanNumber(String? value) {
    if (value == null) return '';
    return value
        .trim()
        .replaceAll(_separators, '')
        .replaceFirst(_leadingZeros, '');
  }

  // Parsing angka (null bila tidak valid)

  static int? parsePrice(String? value) {
    final cleaned = _cleanNumber(value);
    if (cleaned.isEmpty || !_digitsOnly.hasMatch(cleaned)) return null;
    if (cleaned.length > 9) return null;

    final price = int.tryParse(cleaned);
    if (price == null || price < 1 || price > maxPrice) return null;
    return price;
  }

  static int? parseStock(String? value) {
    final cleaned = _cleanNumber(value);
    if (cleaned.isEmpty || !_digitsOnly.hasMatch(cleaned)) return null;
    if (cleaned.length > 6) return null;

    final stock = int.tryParse(cleaned);
    if (stock == null || stock > maxStock) return null;
    return stock;
  }

  // Validasi

  static String? validateName(String? value) {
    final text = normalizeName(value);

    if (text.isEmpty) return 'Nama produk wajib diisi.';
    if (!_hasLetterOrDigit.hasMatch(text)) {
      return 'Nama produk harus berisi huruf atau angka.';
    }

    final length = text.runes.length;
    if (length < nameMinLength) {
      return 'Nama produk minimal $nameMinLength karakter.';
    }
    if (length > nameMaxLength) {
      return 'Nama produk maksimal $nameMaxLength karakter.';
    }

    return null;
  }

  /// Opsional: kosong dianggap valid.
  static String? validateDescription(String? value) {
    final text = normalizeDescription(value);

    if (text.isNotEmpty && text.runes.length > descriptionMaxLength) {
      return 'Deskripsi maksimal $descriptionMaxLength karakter.';
    }

    return null;
  }

  static String? validatePrice(String? value) {
    final cleaned = _cleanNumber(value);

    if (cleaned.isEmpty) return 'Harga wajib diisi.';
    if (!_digitsOnly.hasMatch(cleaned)) {
      return 'Harga harus berupa angka bulat, tanpa "Rp" atau koma.';
    }
    if (cleaned.length > 9 || int.parse(cleaned) > maxPrice) {
      return 'Harga maksimal Rp 100.000.000.';
    }
    if (int.parse(cleaned) < 1) return 'Harga harus lebih dari 0.';

    return null;
  }

  static String? validateStock(String? value) {
    final cleaned = _cleanNumber(value);

    if (cleaned.isEmpty) return 'Stok wajib diisi.';
    if (!_digitsOnly.hasMatch(cleaned)) {
      return 'Stok harus berupa angka bulat 0 atau lebih.';
    }
    if (cleaned.length > 6 || int.parse(cleaned) > maxStock) {
      return 'Stok maksimal 100.000.';
    }

    return null;
  }

  static String? validateCategory(String? value) {
    if (value == null || value.isEmpty) return 'Pilih kategori produk.';
    if (!ProductCategories.isValid(value)) {
      return 'Kategori tidak dikenal. Pilih dari daftar.';
    }
    return null;
  }
}
