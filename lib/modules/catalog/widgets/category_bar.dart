import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/catalog_controller.dart';
import '../../../core/theme/app_text_style.dart';

class CategoryBar extends GetView<CatalogController> {
  const CategoryBar({super.key});

  static const _iconRules = <List<String>, IconData>{
    ['makan', 'kuliner', 'snack']: Icons.restaurant_outlined,
    ['minum', 'kopi']: Icons.local_cafe_outlined,
    ['fashion', 'batik', 'pakaian', 'tenun']: Icons.checkroom_outlined,
    ['kerajinan', 'craft', 'anyam']: Icons.handyman_outlined,
    ['dekor', 'rumah']: Icons.chair_outlined,
  };

  static IconData _icon(String name) {
    final n = name.toLowerCase();
    if (n == 'semua') return Icons.apps_rounded;
    for (final e in _iconRules.entries) {
      if (e.key.any(n.contains)) return e.value;
    }
    return Icons.local_offer_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Obx(() {
          final selected = controller.category.value;
          final cats = ['', ...controller.categories];

          return SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final value = cats[i];
                final label = value.isEmpty ? 'Semua' : value;
                final active = selected == value;

                return ChoiceChip(
                  selected: active,
                  showCheckmark: false,
                  avatar: Icon(
                    _icon(label),
                    size: 18,
                    color: active ? s.onPrimary : s.primary,
                  ),
                  label: Text(
                    label,
                    style: bodyStyle(
                      size: 13,
                      w: FontWeight.w800,
                      c: active ? s.onPrimary : s.onSurface,
                    ),
                  ),
                  selectedColor: s.primary,
                  backgroundColor: s.surface,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: active ? s.primary : s.outlineVariant,
                    ),
                  ),
                  onSelected: (_) => controller.category.value =
                      (active && value.isNotEmpty) ? '' : value,
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
