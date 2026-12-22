import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_network_image.dart';
import '../controllers/product_controller.dart';
import '../../cart/controllers/cart_controller.dart';

class ProductView extends GetView<ProductController> {
  const ProductView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          Obx(() {
            final count = Get.find<CartController>().lines.fold<int>(
              0,
              (sum, l) => sum + l.item.quantity,
            );
            return IconButton(
              onPressed: () => Get.toNamed(AppRoutes.cart),
              icon: Badge.count(
                count: count,
                isLabelVisible: count > 0,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            );
          }),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.error.value),
                TextButton(
                  onPressed: controller.load,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }

        final p = controller.product.value!;
        return ListView(
          children: [
            AppNetworkImage(
              url: p.imageUrls.isEmpty ? null : p.imageUrls.first,
              width: double.infinity,
              height: 280,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    rupiah(p.price),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Toko: ${controller.storeName.value}'),
                  Text('Stok: ${p.stock}'),
                  const SizedBox(height: 12),
                  Text(p.description),
                  const SizedBox(height: 24),
                  if (!controller.bisaDibeli)
                    const Text('Produk sedang tidak tersedia.')
                  else ...[
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: controller.kurang,
                        ),
                        Text('${controller.quantity.value}'),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: controller.tambah,
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: controller.tambahKeKeranjang,
                      child: const Text('Tambah ke Keranjang'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
