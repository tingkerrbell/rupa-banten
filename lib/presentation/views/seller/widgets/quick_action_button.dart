import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

import '../../../../modules/chat/widgets/chat_unread_badge.dart';

/// Satu aksi cepat pada Seller Dashboard.
///
/// Aktif atau tidaknya ditentukan hanya oleh [onTap]:
/// - [onTap] diisi  -> aktif (dapat diketuk, tampil panah).
/// - [onTap] null   -> nonaktif (tidak responsif, tampil [disabledHint]).
///
/// Widget ini tidak mengenal rute. Selama halaman tujuan belum ada, view cukup
/// memberi `onTap: null`. Setelah halamannya tersedia, view mengisi callback
/// navigasinya tanpa mengubah widget ini.
///
/// Status nonaktif ditandai teks dan ikon, bukan hanya warna pudar
/// (Design System §13).
class QuickActionButton extends StatelessWidget {
  const QuickActionButton({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.disabledHint = 'Segera hadir',
  });

  final IconData icon;
  final String title;

  /// Keterangan singkat di bawah judul. Diabaikan saat nonaktif, karena
  /// tempatnya dipakai [disabledHint].
  final String? subtitle;

  /// Null berarti aksi nonaktif.
  final VoidCallback? onTap;

  /// Teks yang tampil saat nonaktif.
  final String disabledHint;

  // Nilai dari Design System: kartu radius 16, kelipatan 4, sentuh >= 48.
  static const double _radius = 16;
  static const double _minHeight = 56;
  static const double _iconCircleSize = 40;
  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 8,
  );

  // Warna "Disabled" dari Design System (#B8B0A5) belum ada di AppColors.
  // Dipakai sebagai konstanta lokal untuk ikon; teks tetap memakai warna
  // yang terbaca. app_colors.dart tidak diubah.
  static const Color _disabledIcon = Color(0xFFB8B0A5);

  bool get _enabled => onTap != null;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final titleStyle = textTheme.bodyMedium?.copyWith(
      // Body Medium 14, SemiBold.
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: _enabled ? AppColors.charcoal : AppColors.mutedBrown,
    );

    final detailStyle = textTheme.bodySmall?.copyWith(
      // Body Small 12, Regular.
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.mutedBrown,
    );

    final detail = _enabled ? subtitle : disabledHint;
    final hasDetail = detail != null && detail.isNotEmpty;

    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      excludeSemantics: true,
      label: _semanticLabel(detail),
      onTap: onTap,
      child: Material(
        color: AppColors.softWhite,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: const BorderSide(color: AppColors.borderSand),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: _padding,
              child: Row(
                children: [
                  Container(
                    width: _iconCircleSize,
                    height: _iconCircleSize,
                    decoration: BoxDecoration(
                      color: _enabled
                          ? AppColors.warmSand
                          : AppColors.ivoryCream,
                      shape: BoxShape.circle,
                    ),
                    child: _enabled && icon == Icons.chat_bubble_outline
                        ? ChatUnreadBadge(
                            child: Icon(
                              icon,
                              size: 20,
                              color: AppColors.heritageBrown,
                            ),
                          )
                        : Icon(
                            _enabled ? icon : Icons.lock_outline,
                            size: 20,
                            color: _enabled
                                ? AppColors.heritageBrown
                                : _disabledIcon,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: titleStyle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (hasDetail) ...[
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            style: detailStyle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_enabled) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: AppColors.mutedBrown,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _semanticLabel(String? detail) {
    if (detail == null || detail.isEmpty) return title;
    return '$title, $detail';
  }
}
