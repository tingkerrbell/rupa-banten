import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../modules/chat/widgets/chat_unread_badge.dart';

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
  final String? subtitle;
  final VoidCallback? onTap;
  final String disabledHint;

  static const double _radius = 16;
  static const double _minHeight = 76;

  bool get _enabled => onTap != null;

  @override
  Widget build(BuildContext context) {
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
        color: _enabled ? AppColors.softWhite : AppColors.ivoryCream,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: BorderSide(
            color: _enabled ? AppColors.borderSand : AppColors.warmSand,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: _enabled
                          ? AppColors.heritageBrown
                          : AppColors.warmSand,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    alignment: Alignment.center,
                    child: _enabled && icon == Icons.chat_bubble_outline
                        ? ChatUnreadBadge(
                            child: Icon(
                              icon,
                              size: 21,
                              color: AppColors.turmericGold,
                            ),
                          )
                        : Icon(
                            _enabled ? icon : Icons.lock_outline,
                            size: 21,
                            color: _enabled
                                ? AppColors.turmericGold
                                : AppColors.mutedBrown,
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
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.charcoal,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        if (hasDetail) ...[
                          const SizedBox(height: 4),
                          Text(
                            detail,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _enabled
                                  ? AppColors.mutedBrown
                                  : AppColors.error,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_enabled) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.heritageBrown,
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
