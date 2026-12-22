import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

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

  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final unavailable = hasError || value == null;

    return Semantics(
      container: true,
      button: onTap != null,
      excludeSemantics: true,
      label: _semanticLabel(),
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
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 4,
                  color: unavailable ? AppColors.error : AppColors.turmericGold,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 17, 15, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.heritageBrown,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            icon,
                            size: 19,
                            color: AppColors.turmericGold,
                          ),
                        ),
                        const Spacer(),
                        if (onTap != null && hasError)
                          const Icon(
                            Icons.refresh_rounded,
                            size: 18,
                            color: AppColors.heritageBrown,
                          )
                        else
                          Icon(
                            Icons.trending_up_rounded,
                            size: 18,
                            color: unavailable
                                ? AppColors.mutedBrown
                                : AppColors.turmericGold,
                          ),
                      ],
                    ),
                    const SizedBox(height: 17),
                    Text(
                      unavailable ? '—' : value.toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: unavailable
                            ? AppColors.mutedBrown
                            : AppColors.heritageBrown,
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.charcoal,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    if (hasError) ...[
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 14,
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              onTap != null
                                  ? 'Gagal dimuat. Ketuk untuk coba lagi'
                                  : 'Gagal dimuat',
                              style: const TextStyle(
                                color: AppColors.error,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else if (caption != null && caption!.isNotEmpty) ...[
                      const SizedBox(height: 9),
                      Text(
                        caption!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mutedBrown,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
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
