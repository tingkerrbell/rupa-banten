import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Satu baris pada daftar chat.
///
/// Murni presentasi. Penanda belum dibaca berupa teks "n baru" (angka dan
/// kata, tidak hanya warna). Waktu singkat: jam bila hari ini, "Kemarin",
/// nama hari bila dalam 6 hari terakhir, selain itu tanggal.
class ChatTile extends StatelessWidget {
  const ChatTile({
    super.key,
    required this.name,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.unreadCount,
    required this.lastSentByMe,
    required this.onTap,
    this.now,
  });

  final String name;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool lastSentByMe;
  final VoidCallback? onTap;

  /// Waktu acuan untuk format relatif (untuk pengujian). Default: sekarang.
  final DateTime? now;

  static const double _radius = 16;
  static const double _avatarSize = 48;
  static const int _maxBadgeCount = 99;

  static const List<String> _weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasUnread = unreadCount > 0;

    final displayName = name.trim().isEmpty ? 'Tanpa nama' : name.trim();
    final preview = lastMessage.trim().isEmpty
        ? 'Belum ada pesan'
        : (lastSentByMe ? 'Anda: ${lastMessage.trim()}' : lastMessage.trim());
    final time = _formatShortTime(lastMessageAt, now ?? DateTime.now());
    final badge = _badgeText(unreadCount);

    return Semantics(
      container: true,
      button: onTap != null,
      excludeSemantics: true,
      label:
          '$displayName. ${hasUnread ? '$badge. ' : ''}$preview. '
          '${time.isEmpty ? '' : time}',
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
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _Avatar(name: displayName),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 14,
                                  fontWeight: hasUnread
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: AppColors.charcoal,
                                ),
                              ),
                            ),
                            if (time.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Text(
                                time,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 12,
                                  color: AppColors.mutedBrown,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                preview,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
                                  fontWeight: hasUnread
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: hasUnread
                                      ? AppColors.charcoal
                                      : AppColors.mutedBrown,
                                ),
                              ),
                            ),
                            if (hasUnread) ...[
                              const SizedBox(width: 8),
                              _UnreadBadge(text: badge),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _badgeText(int count) {
    if (count <= 0) return '';
    return count > _maxBadgeCount ? '$_maxBadgeCount+ baru' : '$count baru';
  }

  /// Waktu singkat relatif terhadap [now] (zona waktu lokal).
  static String _formatShortTime(DateTime? value, DateTime now) {
    if (value == null) return '';

    final then = value.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(then.year, then.month, then.day);
    final days = today.difference(day).inDays;

    // Hari ini (atau waktu di masa depan akibat selisih jam perangkat).
    if (days <= 0) {
      final hour = then.hour.toString().padLeft(2, '0');
      final minute = then.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }

    if (days == 1) return 'Kemarin';
    if (days < 7) return _weekdays[then.weekday - 1];

    final dd = then.day.toString().padLeft(2, '0');
    final mm = then.month.toString().padLeft(2, '0');
    return '$dd/$mm/${then.year}';
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = String.fromCharCode(name.runes.first).toUpperCase();

    return Container(
      width: ChatTile._avatarSize,
      height: ChatTile._avatarSize,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.warmSand,
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.heritageBrown,
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.heritageBrown,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.softWhite,
          ),
        ),
      ),
    );
  }
}