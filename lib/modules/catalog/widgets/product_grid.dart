import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../controllers/catalog_controller.dart';
import 'product_card.dart';
import 'skeleton_card.dart';
import 'state_message.dart';

class ProductGrid extends GetView<CatalogController> {
  const ProductGrid({super.key});

  static const _grid = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: 14,
    crossAxisSpacing: 14,
    childAspectRatio: 0.68,
  );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: _grid,
            delegate: SliverChildBuilderDelegate(
              (_, __) => const SkeletonCard(),
              childCount: 6,
            ),
          ),
        );
      }

      if (controller.error.value.isNotEmpty) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: StateMessage(
            icon: Icons.wifi_off_rounded,
            title: 'Oops, ada kendala',
            message: controller.error.value,
            actionLabel: 'Coba lagi',
            onAction: controller.loadProducts,
          ),
        );
      }

      final items = controller.filtered;
      if (items.isEmpty) {
        return const SliverFillRemaining(
          hasScrollBody: false,
          child: StateMessage(
            icon: Icons.search_off_rounded,
            title: 'Produk tidak ditemukan',
            message: 'Coba pilih kategori lain ya.',
          ),
        );
      }

      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverGrid(
          gridDelegate: _grid,
          delegate: SliverChildBuilderDelegate((_, i) {
            final p = items[i];
            return ProductCard(
              name: p.name,
              price: p.price,
              imageUrl: p.imageUrls.isEmpty ? null : p.imageUrls.first,
              onTap: () =>
                  Get.toNamed(AppRoutes.productDetail, arguments: p.id),
            );
          }, childCount: items.length),
        ),
      );
    });
  }
}
