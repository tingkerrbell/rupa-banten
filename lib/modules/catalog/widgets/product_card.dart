import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/format.dart'; // <- sesuaikan: formatter rupiah yang sudah ada
import '../../../core/theme/app_text_style.dart'; // <- sesuaikan: text style yang sudah ada

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.onTap,
  });

  final String name;
  final dynamic price;
  final String? imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;

    Widget fallback(IconData icon) => Container(
      color: s.surfaceContainerHighest,
      child: Icon(icon, size: 44, color: s.onSurfaceVariant),
    );

    return Card(
      elevation: 3,
      shadowColor: Colors.black26,
      color: s.surface,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  imageUrl == null
                      ? fallback(Icons.image_outlined)
                      : CachedNetworkImage(
                          imageUrl: imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(color: s.surfaceContainerHighest),
                          errorWidget: (_, __, ___) =>
                              fallback(Icons.broken_image_outlined),
                        ),
                  Positioned(top: 8, left: 8, child: _Badge(color: s.primary)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: titleStyle(
                            size: 16,
                            w: FontWeight.w700,
                            c: s.onSurface,
                            h: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          rupiah(price),
                          style: bodyStyle(
                            size: 15,
                            w: FontWeight.w900,
                            c: s.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: s.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_outward_rounded,
                      size: 18,
                      color: s.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            'UMKM Lokal',
            style: bodyStyle(size: 10, w: FontWeight.w900, c: color),
          ),
        ],
      ),
    );
  }
}
