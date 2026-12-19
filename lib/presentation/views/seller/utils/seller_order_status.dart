import 'dart:ui';

import '../../../../core/theme/app_colors.dart';

/// Pemetaan status pesanan untuk UI seller.
///
/// Firestore menyimpan kode (bahasa Inggris, mis. `pending`), sedangkan UI
/// menampilkan label Indonesia. Pemetaan ini hanya ada di layer presentasi:
/// OrderModel dan OrderRepository tidak diubah.
///
/// Sesuai Design System, status tidak boleh hanya berupa warna; widget wajib
/// menampilkan [label] sebagai teks.
enum SellerOrderStatus {
  pending('pending', 'Menunggu Konfirmasi'),
  processing('processing', 'Diproses'),
  shipped('shipped', 'Dikirim'),
  completed('completed', 'Selesai'),
  cancelled('cancelled', 'Dibatalkan'),

  /// Kode yang tidak dikenal (mis. nilai kosong atau typo dari sisi lain).
  unknown('', 'Status Tidak Dikenal');

  const SellerOrderStatus(this.code, this.label);

  /// Kode yang disimpan di Firestore.
  final String code;

  /// Label Indonesia untuk ditampilkan di UI.
  final String label;

  // Warna "Information" dari Design System belum ada di AppColors, sehingga
  // dipakai sebagai konstanta lokal (app_colors.dart tidak diubah).
  static const Color _information = Color(0xFF56758A);

  /// Mengubah kode dari Firestore menjadi status.
  /// Toleran terhadap spasi dan huruf besar/kecil; selain itu [unknown].
  static SellerOrderStatus fromCode(String? raw) {
    final normalized = raw?.trim().toLowerCase();

    if (normalized == null || normalized.isEmpty) {
      return SellerOrderStatus.unknown;
    }

    for (final status in SellerOrderStatus.values) {
      if (status != SellerOrderStatus.unknown && status.code == normalized) {
        return status;
      }
    }

    return SellerOrderStatus.unknown;
  }

  /// Warna semantik utama (untuk titik penanda atau garis tepi badge).
  Color get accentColor {
    switch (this) {
      case SellerOrderStatus.pending:
        return AppColors.turmericGold; // Warning
      case SellerOrderStatus.processing:
      case SellerOrderStatus.shipped:
        return _information; // Information
      case SellerOrderStatus.completed:
        return AppColors.forestHeritage; // Success
      case SellerOrderStatus.cancelled:
        return AppColors.error; // Error
      case SellerOrderStatus.unknown:
        return AppColors.mutedBrown;
    }
  }

  /// Warna teks label. Emas kurang terbaca sebagai teks di atas latar terang,
  /// sehingga status pending memakai coklat gelap.
  Color get foregroundColor {
    switch (this) {
      case SellerOrderStatus.pending:
        return AppColors.heritageBrown;
      default:
        return accentColor;
    }
  }

  /// Latar badge: warna semantik versi transparan.
  Color get backgroundColor => accentColor.withValues(alpha: 0.16);
}
