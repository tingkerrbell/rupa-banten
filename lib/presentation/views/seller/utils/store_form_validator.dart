/// Panjang dihitung dari teks yang sudah dinormalisasi.
abstract final class StoreFormValidator {
  const StoreFormValidator._();

  static const int nameMinLength = 3;
  static const int nameMaxLength = 60;
  static const int addressMinLength = 10;
  static const int addressMaxLength = 200;
  static const int descriptionMaxLength = 300;

  // Minimal satu huruf atau angka (semua aksara), agar input yang hanya
  // berisi tanda baca tidak lolos.
  static final RegExp _hasLetterOrDigit = RegExp(
    r'[\p{L}\p{N}]',
    unicode: true,
  );
  static final RegExp _anyWhitespace = RegExp(r'\s+');
  static final RegExp _manyNewlines = RegExp(r'\n{3,}');

  /// Nama dan alamat: hapus spasi di tepi dan ubah setiap rangkaian
  /// spasi/tab/baris baru menjadi satu spasi.
  static String normalizeSingleLine(String? value) {
    if (value == null) return '';
    return value.trim().replaceAll(_anyWhitespace, ' ');
  }

  /// Deskripsi: pertahankan baris baru, tetapi seragamkan akhir baris,
  /// batasi baris kosong beruntun, dan hapus spasi di tepi.
  static String normalizeMultiLine(String? value) {
    if (value == null) return '';
    return value
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim()
        .replaceAll(_manyNewlines, '\n\n');
  }

  /// Nilai deskripsi untuk disimpan: null bila kosong setelah normalisasi,
  /// agar dokumen tidak menyimpan string kosong.
  static String? normalizeDescription(String? value) {
    final normalized = normalizeMultiLine(value);
    return normalized.isEmpty ? null : normalized;
  }

  // Validasi

  static String? validateName(String? value) {
    final text = normalizeSingleLine(value);

    if (text.isEmpty) return 'Nama toko wajib diisi.';
    if (!_hasLetterOrDigit.hasMatch(text)) {
      return 'Nama toko harus berisi huruf atau angka.';
    }

    final length = text.runes.length;
    if (length < nameMinLength) {
      return 'Nama toko minimal $nameMinLength karakter.';
    }
    if (length > nameMaxLength) {
      return 'Nama toko maksimal $nameMaxLength karakter.';
    }

    return null;
  }

  static String? validateAddress(String? value) {
    final text = normalizeSingleLine(value);

    if (text.isEmpty) return 'Alamat toko wajib diisi.';
    if (!_hasLetterOrDigit.hasMatch(text)) {
      return 'Alamat toko harus berisi huruf atau angka.';
    }

    final length = text.runes.length;
    if (length < addressMinLength) {
      return 'Alamat toko minimal $addressMinLength karakter. '
          'Tulis alamat selengkapnya.';
    }
    if (length > addressMaxLength) {
      return 'Alamat toko maksimal $addressMaxLength karakter.';
    }

    return null;
  }

  /// Deskripsi bersifat opsional: kosong dianggap valid.
  static String? validateDescription(String? value) {
    final text = normalizeMultiLine(value);

    if (text.isEmpty) return null;

    if (text.runes.length > descriptionMaxLength) {
      return 'Deskripsi maksimal $descriptionMaxLength karakter.';
    }

    return null;
  }
}
