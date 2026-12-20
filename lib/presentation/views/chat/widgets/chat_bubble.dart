import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/chat_message_model.dart';

/// Gelembung satu pesan chat.
///
/// Pesan sendiri di kanan, pesan lawan di kiri. Jam kirim berformat HH:mm
/// (waktu lokal); bila [ChatMessageModel.createdAt] belum ada, tampil
/// "Mengirim…" dengan ikon (status tidak hanya berupa warna).
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message, required this.isMine});

  final ChatMessageModel message;
  final bool isMine;

  static const double _maxWidth = 420;
  static const double _radius = 16;
  static const double _tailRadius = 4;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = (screenWidth * 0.78).clamp(0.0, _maxWidth);

    final background = isMine ? AppColors.heritageBrown : AppColors.warmSand;
    final textColor = isMine ? AppColors.softWhite : AppColors.charcoal;
    final metaColor = isMine
        ? AppColors.softWhite.withValues(alpha: 0.75)
        : AppColors.mutedBrown;

    final time = _formatTime(message.createdAt);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label:
          '${isMine ? 'Pesan Anda' : 'Pesan masuk'}: ${message.text}. '
          '${time ?? 'Sedang dikirim'}',
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(_radius),
                topRight: const Radius.circular(_radius),
                bottomLeft: Radius.circular(isMine ? _radius : _tailRadius),
                bottomRight: Radius.circular(isMine ? _tailRadius : _radius),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SelectableText(
                      message.text,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        height: 1.35,
                        color: textColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (time == null) ...[
                        Icon(Icons.schedule, size: 12, color: metaColor),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        time ?? 'Mengirim…',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: metaColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// "HH:mm" waktu lokal, atau null bila waktu belum tersedia.
  static String? _formatTime(DateTime? value) {
    if (value == null) return null;

    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }
}