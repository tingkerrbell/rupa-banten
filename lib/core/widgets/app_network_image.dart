import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({super.key, this.url, this.width, this.height});

  final String? url;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final u = url?.trim();
    return SizedBox(
      width: width,
      height: height,
      child: (u == null || u.isEmpty)
          ? const Icon(Icons.image_outlined, size: 32)
          : CachedNetworkImage(
              imageUrl: u,
              fit: BoxFit.cover,
              placeholder: (_, __) => const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
            ),
    );
  }
}
