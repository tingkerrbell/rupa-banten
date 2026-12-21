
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
            SliverToBoxAdapter(
              child: _CatalogSearchBar(controller: controller),
            ),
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
        child: Obx(
          () => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  controller.category.value.isEmpty
                      ? 'Produk Pilihan'
                      : controller.category.value,
                  style: titleStyle(size: 24, c: s.onSurface),
                ),
              ),
              if (!controller.isLoading.value)
                Text(
                  '${controller.filtered.length} produk',
                  style: bodyStyle(size: 12, c: s.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogSearchBar extends StatefulWidget {
  final CatalogController controller;

  const _CatalogSearchBar({required this.controller});

  @override
  State<_CatalogSearchBar> createState() => _CatalogSearchBarState();
}

class _CatalogSearchBarState extends State<_CatalogSearchBar> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.controller.keyword.value,
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _textController.clear();
    widget.controller.keyword.value = '';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _textController,
        onChanged: (value) {
          widget.controller.keyword.value = value.trim();
        },
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Cari produk yang kamu inginkan...',
          hintStyle: const TextStyle(
            color: Color(0xFF9B9285),
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF8B684A),
          ),
          suffixIcon: Obx(
            () => widget.controller.keyword.value.isNotEmpty
                ? IconButton(
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close_rounded),
                    color: const Color(0xFF8B684A),
                  )
                : const SizedBox.shrink(),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE8DFD1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE8DFD1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFF8B684A),
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
