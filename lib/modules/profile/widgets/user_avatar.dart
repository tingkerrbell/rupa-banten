import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.radius = 48,
  });

  final String name;
  final String? photoUrl;
  final double radius;

  String get _initial {
    final trimmed = name.trim();

    if (trimmed.isEmpty) return '?';

    final words = trimmed.split(RegExp(r'\s+'));

    if (words.length == 1) {
      return words.first.characters.first.toUpperCase();
    }

    return '${words.first.characters.first}${words.last.characters.first}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final url = photoUrl?.trim() ?? '';
    final diameter = radius * 2;

    if (url.isEmpty) {
      return _fallbackAvatar(diameter);
    }

    return SizedBox(
      width: diameter,
      height: diameter,
      child: ClipOval(
        child: CachedNetworkImage(
          key: ValueKey(url),
          imageUrl: url,
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          placeholder: (context, url) {
            return _fallbackAvatar(diameter);
          },
          errorWidget: (context, url, error) {
            debugPrint('USER AVATAR ERROR: $error');
            return _fallbackAvatar(diameter);
          },
          imageBuilder: (context, imageProvider) {
            return Image(
              image: imageProvider,
              width: diameter,
              height: diameter,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              gaplessPlayback: true,
            );
          },
        ),
      ),
    );
  }

  Widget _fallbackAvatar(double diameter) {
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      color: AppColors.warmSand,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          _initial,
          style: TextStyle(
            color: AppColors.heritageBrown,
            fontSize: radius * 0.7,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
