import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/catalog_controller.dart';
import '../widgets/catalog_bottom_nav.dart';
import '../widgets/catalog_header.dart';
import '../../../core/theme/app_text_style.dart';
import '../widgets/category_bar.dart';
import '../widgets/product_grid.dart';

class CatalogView extends GetView<CatalogController> {
  const CatalogView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F0),
      bottomNavigationBar: const CatalogBottomNav(),
      body: RefreshIndicator(
        onRefresh: controller.loadProducts,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const CatalogHeader(),
            const CategoryBar(),
            _sectionTitle(context),
            const ProductGrid(),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Obx(() => Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    controller.category.value.isEmpty ? 'Produk Pilihan' : controller.category.value,
                    style: titleStyle(size: 24, c: s.onSurface),
                  ),
                ),
                if (!controller.isLoading.value)
                  Text('${controller.filtered.length} produk',
                      style: bodyStyle(size: 12, c: s.onSurfaceVariant)),
              ],
            )),
      ),
    );
  }
}