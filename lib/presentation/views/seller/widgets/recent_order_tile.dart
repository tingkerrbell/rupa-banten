import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/order_model.dart';
import 'order_status_badge.dart';

/// Satu baris pesanan pada daftar "Pesanan Terbaru" di Seller Dashboard.
///
/// Murni presentasi: menerima [OrderModel] apa adanya. Status dipetakan oleh
/// [OrderStatusBadge], dan tile tidak mengakses data apa pun.
///
/// [onTap] opsional. Selama halaman detail pesanan belum ada, biarkan null
/// agar tile tidak tampil seperti tombol.
class RecentOrderTile extends StatelessWidget {
  const RecentOrderTile({super.key, required this.order, this.onTap});

  final OrderModel order;
  final VoidCallback? onTap;

  // Nilai dari Design System: kartu radius 16, padding 16, spasi kelipatan 4.
  static const double _radius = 16;
  static const EdgeInsets _padding = EdgeInsets.all(16);
  static const int _shortIdLength = 8;

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final titleStyle = textTheme.bodyMedium?.copyWith(
      // Body Medium 14, SemiBold.
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.charcoal,
    );

    final summaryStyle = textTheme.bodyMedium?.copyWith(
      // Body Medium 14, Regular.
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.charcoal,
    );

    final metaStyle = textTheme.bodySmall?.copyWith(
      // Body Small 12, Regular.
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.mutedBrown,
    );

    final totalStyle = textTheme.bodyLarge?.copyWith(
      // Body Large 16, SemiBold: harga mudah dipindai.
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.heritageBrown,
    );

    return Material(
      color: AppColors.softWhite,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: const BorderSide(color: AppColors.borderSand),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: _padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      'Pesanan #${_shortId(order.id)}',
                      style: titleStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(child: OrderStatusBadge(status: order.status)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _itemSummary(order.items),
                style: summaryStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      _formatDate(order.createdAt),
                      style: metaStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(_formatRupiah(order.total), style: totalStyle),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ID Firestore panjang dipotong untuk tampilan. Huruf asli dipertahankan
  /// (ID peka huruf besar/kecil) agar tetap bisa dicocokkan dengan data.
  static String _shortId(String id) {
    if (id.length <= _shortIdLength) return id;
    return id.substring(0, _shortIdLength);
  }

  /// Contoh: "Kopi Banten ×2" atau "Kopi Banten ×2 +1 produk lain".
  static String _itemSummary(List<OrderItemModel> items) {
    if (items.isEmpty) return 'Tidak ada item';

    final first = items.first;
    final base = '${first.productName} ×${first.quantity}';

    if (items.length == 1) return base;

    return '$base +${items.length - 1} produk lain';
  }

  /// Contoh: "19 Des 2026, 14:05". Memakai waktu lokal perangkat.
  static String _formatDate(DateTime? value) {
    if (value == null) return 'Tanggal tidak tersedia';

    final local = value.toLocal();
    final day = local.day.toString();
    final month = _months[local.month - 1];
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day $month ${local.year}, $hour:$minute';
  }

  /// Contoh: "Rp 125.000". Rupiah dibulatkan ke bilangan bulat.
  static String _formatRupiah(num amount) {
    final rounded = amount.round();
    final digits = rounded.abs().toString();

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }

    final sign = rounded < 0 ? '-' : '';
    return '${sign}Rp $buffer';
  }
}
