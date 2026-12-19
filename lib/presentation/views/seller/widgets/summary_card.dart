import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Kartu ringkasan angka pada Seller Dashboard.
///
/// Murni presentasi: nilai dikirim dari view (yang membungkusnya dengan Obx).
/// Kondisi gagal ditandai ikon dan teks, bukan hanya warna (Design System §13).
///
/// - [value] berisi angka, atau null bila tidak tersedia (tampil "–").
/// - [hasError] true menampilkan "Gagal dimuat". Controller memakai flag
///   terpisah (productsLoadFailed / ordersLoadFailed) karena jumlah yang gagal
///   dimuat bernilai 0 dan tidak boleh tampil seolah-olah data asli.
/// - [onTap] opsional. Bila diisi saat [hasError], kartu menampilkan
///   "Ketuk untuk coba lagi".
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.hasError = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final int? value;
  final String? caption;
  final bool hasError;
  final VoidCallback? onTap;

  // Nilai dari Design System: kartu radius 16, padding 16, kelipatan 4.
  static const double _radius = 16;
  static const EdgeInsets _padding = EdgeInsets.all(16);
  static const double _iconCircleSize = 40;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final unavailable = hasError || value == null;

    final valueStyle = textTheme.headlineSmall?.copyWith(
      // Heading 2: 24, SemiBold.
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: unavailable ? AppColors.mutedBrown : AppColors.heritageBrown,
    );

    final labelStyle = textTheme.bodyMedium?.copyWith(
      // Body Medium: 14, Regular.
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.charcoal,
    );

    final captionStyle = textTheme.bodySmall?.copyWith(
      // Body Small: 12, Regular.
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.mutedBrown,
    );

    final errorStyle = captionStyle?.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.error,
    );

    return Semantics(
      container: true,
      button: onTap != null,
      excludeSemantics: true,
      label: _semanticLabel(),
      child: Material(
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
                Container(
                  width: _iconCircleSize,
                  height: _iconCircleSize,
                  decoration: const BoxDecoration(
                    color: AppColors.warmSand,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: AppColors.heritageBrown),
                ),
                const SizedBox(height: 12),
                Text(
                  unavailable ? '–' : value.toString(),
                  style: valueStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: labelStyle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (hasError) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.error_outline,
                          size: 14,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          onTap != null
                              ? 'Gagal dimuat. Ketuk untuk coba lagi'
                              : 'Gagal dimuat',
                          style: errorStyle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ] else if (caption != null && caption!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    caption!,
                    style: captionStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _semanticLabel() {
    if (hasError) return '$label: gagal dimuat';
    if (value == null) return '$label: tidak tersedia';

    final extra = (caption != null && caption!.isNotEmpty) ? ', $caption' : '';
    return '$label: $value$extra';
  }
}
